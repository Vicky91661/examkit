import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/imaging/face_check.dart';
import '../../../core/imaging/image_pipeline.dart';
import '../../../core/imaging/image_spec.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../vault/data/vault_doc.dart';
import '../../vault/data/vault_repository.dart';
import '../data/exam_repository.dart';
import '../data/exam_spec.dart';

class _SlotOutcome {
  _SlotOutcome.missing() : file = null, result = null, error = null, missing = true;
  _SlotOutcome.done(this.file, this.result) : error = null, missing = false;
  _SlotOutcome.failed(this.error) : file = null, result = null, missing = false;

  final File? file;
  final ProcessResult? result;
  final Object? error;
  final bool missing;
}

/// Generates every upload file for one exam from the Vault originals.
class KitBuilderScreen extends ConsumerStatefulWidget {
  const KitBuilderScreen({super.key, required this.examId});
  final String examId;

  @override
  ConsumerState<KitBuilderScreen> createState() => _KitBuilderScreenState();
}

class _KitBuilderScreenState extends ConsumerState<KitBuilderScreen> {
  final _outcomes = <String, _SlotOutcome>{};
  bool _running = false;
  ExamSpec? _exam;
  PhotoReport? _photoReport;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
  }

  Future<void> _generate() async {
    setState(() {
      _running = true;
      _outcomes.clear();
    });
    final exam = await ref.read(examByIdProvider(widget.examId).future);
    final vault = await ref.read(vaultProvider.future);
    final profile = await ref.read(profileProvider.future);
    if (exam == null) return;
    _exam = exam;
    final folder = '${exam.id}_${DateFormat('yyyyMMdd', 'en_US').format(DateTime.now())}';
    final name = profile['fullName'] ?? '';
    final repo = ref.read(vaultRepositoryProvider);

    // Find the face once; every photo slot is cropped around it.
    FaceBox? face;
    final photoDoc = vault.primary(DocType.photo);
    if (photoDoc != null && exam.uploads.any((u) => u.spec.process == ImageProcess.photo)) {
      try {
        final report = await checkPhoto(await repo.read(photoDoc));
        face = report.face;
        if (mounted) setState(() => _photoReport = report);
      } catch (_) {
        // ML Kit unavailable (e.g. emulator without Play services): centre crop.
      }
    }

    for (final u in exam.uploads) {
      final doc = vault.primary(u.from);
      if (doc == null) {
        setState(() => _outcomes[u.slot] = _SlotOutcome.missing());
        continue;
      }
      try {
        final src = await repo.read(doc);
        final r = await processImageInBackground(
          src,
          u.spec,
          stripName: name,
          stripDate: DateFormat('dd/MM/yyyy', 'en_US').format(doc.addedOn),
          face: u.spec.process == ImageProcess.photo ? face : null,
        );
        final fileName = '${u.slot}${name.isEmpty ? '' : '_${AppFiles.safeName(name)}'}.jpg';
        final f = await AppFiles.saveExport(folder, fileName, r.bytes);
        if (!mounted) return;
        setState(() => _outcomes[u.slot] = _SlotOutcome.done(f, r));
      } catch (e) {
        if (!mounted) return;
        setState(() => _outcomes[u.slot] = _SlotOutcome.failed(e));
      }
    }
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final exam = _exam;
    final files = _outcomes.values.map((o) => o.file).whereType<File>().toList();
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(exam == null ? l.examKit : l.examKitTitle(exam.name))),
      body: exam == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_photoReport != null && !_photoReport!.ok)
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.face_retouching_off),
                      title: Text(l.photoMayBeRejected),
                      subtitle: Text(l.photoProblems(_photoReport!)),
                      trailing: TextButton(onPressed: () => context.go('/vault'), child: Text(l.retake)),
                    ),
                  ),
                for (final u in exam.uploads) _slotCard(u),
                const SizedBox(height: 16),
                BusyButton(
                  label: files.isEmpty ? l.generating : l.shareAllFiles(files.length),
                  icon: Icons.share,
                  busy: _running,
                  onPressed: files.isEmpty
                      ? null
                      : () => AppFiles.share(files, text: l.uploadFilesShareText(exam.name)),
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: _running ? null : _generate, child: Text(l.generateAgain)),
              ],
            ),
    );
  }

  Widget _slotCard(UploadSlot u) {
    final l = context.l10n;
    final o = _outcomes[u.slot];
    if (o == null) {
      return Card(
        child: ListTile(
          title: Text(u.label),
          subtitle: Text(u.spec.describe),
          trailing: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }
    if (o.missing) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.add_a_photo_outlined),
          title: Text(u.label),
          subtitle: Text(l.addDocFirst(l.docLabel(u.from))),
          trailing: TextButton(onPressed: () => context.go('/vault'), child: Text(l.openVault)),
        ),
      );
    }
    if (o.error != null) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.error, color: Theme.of(context).colorScheme.error),
          title: Text(u.label),
          subtitle: Text(l.error(o.error!)),
        ),
      );
    }
    final r = o.result!;
    return OutputCard(
      file: o.file!,
      title: u.label,
      checks: r.checks,
      preview: r.bytes,
      note: [if (u.note != null) u.note!, if (r.padded) l.paddedNote].join('\n').ifEmptyNull,
    );
  }
}

extension on String {
  String? get ifEmptyNull => isEmpty ? null : this;
}
