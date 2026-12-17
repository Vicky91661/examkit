import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../core/imaging/face_check.dart';
import '../../../core/imaging/readable_image.dart';
import '../../../core/imaging/document_scan.dart';
import '../../../core/imaging/image_pipeline.dart';
import '../../../core/pdf/pdf_tools.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/page_editor.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../ocr/data/certificate_dates.dart';
import '../../ocr/data/ocr_reader.dart';
import '../../ocr/presentation/ocr_import_screen.dart';
import '../data/vault_doc.dart';
import '../data/vault_repository.dart';
import '../../../app/theme.dart';

class VaultScreen extends ConsumerWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vault = ref.watch(vaultProvider);
    final l = context.l10n;
    final fits = headerFits(context, title: l.navVault, pill: l.onPhone, buttons: [l.toolMyFiles]);
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: HeaderTitle(l.navVault, pill: HeaderPill(icon: Icons.smartphone, label: l.onPhone, compact: !fits)),
        actions: [
          HeaderPillButton(
            icon: Icons.folder_open_outlined,
            label: l.toolMyFiles,
            onPressed: () => context.go('/tools/files'),
            compact: !fits,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(
        child: vault.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (docs) {
            final uploads = DocType.inGroup(DocGroup.examUploads).toList();
            final essential = DocType.essentialUploads.toList();
            final ready = essential.where(docs.has).length;
            final certs = DocType.values.where((t) => t.group != DocGroup.examUploads).toList();
            final certsAdded = certs.where(docs.has).length;
            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                HeaderBand(children: [
                  HeaderSubtitle(l.vaultIntro),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(
                        child: HeaderStat(
                          label: l.docGroupExamUploads,
                          ring: ready / essential.length,
                          ringLabel: '$ready/${essential.length}',
                          value: ready >= essential.length ? l.statReady : l.statLeft(essential.length - ready),
                          caption: l.homeUploadsReady,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: HeaderStat(
                          label: l.vaultCertificates,
                          ring: certsAdded / certs.length,
                          ringLabel: '$certsAdded/${certs.length}',
                          value: l.statAdded,
                          caption: l.docsAddedCount(certsAdded, certs.length),
                        ),
                      ),
                    ]),
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionHeader(
                      l.docGroupLabel(DocGroup.examUploads),
                      trailing: Text(l.vaultReadyOf(ready, essential.length),
                          style: Theme.of(context).textTheme.labelMedium),
                    ),
                    GroupCard(children: [
                      for (final type in uploads) _DocCard(type: type, doc: docs.primary(type)),
                    ]),
                    SectionHeader(l.vaultCertificates),
                    for (final g in DocGroup.values.where((g) => g != DocGroup.examUploads))
                      _GroupCard(group: g, docs: docs),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Image upload sources: photo, signature, thumb, declaration.
class _DocCard extends ConsumerWidget {
  const _DocCard({required this.type, this.doc});
  final DocType type;
  final VaultDoc? doc;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final picked = await pickImage(context);
    if (picked == null) return;
    await ref.read(vaultProvider.notifier).add(type, picked.bytes, picked.ext);
    if (!context.mounted) return;
    showSnack(context, context.l10n.docSaved(context.l10n.docLabel(type)));
    if (type == DocType.photo) await _showPhotoCheck(context, picked.bytes);
  }

  Future<void> _showPhotoCheck(BuildContext context, List<int> bytes) async {
    PhotoReport report;
    try {
      report = await checkPhoto(Uint8List.fromList(bytes));
    } catch (_) {
      return; // Face check unavailable on this device.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(report.ok ? Icons.check_circle : Icons.warning_amber,
            color: report.ok ? AppColors.success : Theme.of(ctx).colorScheme.error),
        title: Text(report.ok ? ctx.l10n.photoLooksGood : ctx.l10n.checkYourPhoto),
        content: Text(report.ok ? ctx.l10n.photoAllGood : ctx.l10n.photoProblems(report)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(report.ok ? ctx.l10n.ok : ctx.l10n.keepAnyway)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final d = doc;
    return RowTile(
      leading: d == null ? TintTile(_uploadIcon(type), tint: _uploadTint(type)) : _Thumb(type: type, doc: d, size: 40),
      title: l.docLabel(type),
      subtitle: d == null ? l.docHint(type) : l.addedOn(DateFormat('d MMM yyyy', lang).format(d.addedOn)),
      onTap: d == null ? () => _add(context, ref) : null,
      trailing: d == null
          ? SmallPillButton(label: l.add, onPressed: () => _add(context, ref))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              StatusChip(l.statReady),
              PopupMenuButton<bool>(
                icon: Icon(Icons.more_vert, color: theme.colorScheme.onSurfaceVariant),
                onSelected: (replace) =>
                    replace ? _add(context, ref) : _confirmDelete(context, ref, d, l.docLabel(type)),
                itemBuilder: (_) => [
                  PopupMenuItem(value: true, child: Text(l.replace)),
                  PopupMenuItem(value: false, child: Text(l.delete)),
                ],
              ),
            ]),
    );
  }
}

IconData _uploadIcon(DocType t) => switch (t) {
      DocType.photo => Icons.portrait_outlined,
      DocType.signature || DocType.signatureHindi => Icons.draw_outlined,
      DocType.leftThumb => Icons.fingerprint,
      _ => Icons.edit_note,
    };

Tint _uploadTint(DocType t) => switch (t) {
      DocType.photo => Tint.teal,
      DocType.signature || DocType.signatureHindi => Tint.violet,
      _ => Tint.grey,
    };

/// A collapsible group of certificates (ID, education, category, other).
class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.docs});
  final DocGroup group;
  final VaultFiles docs;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final types = DocType.inGroup(group).toList();
    final added = types.where(docs.has).length;
    final now = DateTime.now();
    final outdated = types.where((t) => docs.isOutdated(t, now)).length;
    final soon = types.where((t) => docs.expiresSoon(t, now)).length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: TintTile(
          switch (group) {
            DocGroup.identity => Icons.badge_outlined,
            DocGroup.education => Icons.school_outlined,
            DocGroup.category => Icons.verified_user_outlined,
            _ => Icons.folder_outlined,
          },
          tint: outdated + soon > 0
              ? Tint.rose
              : switch (group) {
                  DocGroup.identity => Tint.blue,
                  DocGroup.education => Tint.violet,
                  DocGroup.category => Tint.amber,
                  _ => Tint.grey,
                },
        ),
        title: Text(l.docGroupLabel(group), style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          [
            l.docsAddedCount(added, types.length),
            if (outdated > 0) l.docsOutdated(outdated),
            if (soon > 0) l.docsExpireSoon(soon),
          ].join(' · '),
          style: outdated + soon > 0 ? TextStyle(color: Theme.of(context).colorScheme.error) : null,
        ),
        children: [
          for (final t in types) _SlotTile(type: t, files: docs[t] ?? const [], outdated: docs.isOutdated(t, now)),
        ],
      ),
    );
  }
}

/// One certificate slot: a header, then a row per saved file.
class _SlotTile extends ConsumerWidget {
  const _SlotTile({required this.type, required this.files, required this.outdated});
  final DocType type;
  final List<VaultDoc> files;
  final bool outdated;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final picked = await pickDocument(context);
    if (picked == null) return;
    await ref.read(vaultProvider.notifier).add(type, picked.bytes, picked.ext);
    if (!context.mounted) return;
    showSnack(context, context.l10n.docSaved(context.l10n.docLabel(type)));
    // Category certificates go out of date: read their dates right away.
    if (type.group == DocGroup.category) {
      final saved = ref.read(vaultProvider).value?[type]?.lastOrNull;
      if (saved != null) await confirmCertificateDates(context, ref, saved, picked.bytes);
    }
  }

  /// Joins every file in the slot (photos and PDFs, in order) into one PDF.
  Future<void> _combine(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(vaultRepositoryProvider);
    try {
      final parts = <Uint8List>[];
      for (final d in files) {
        final bytes = await repo.read(d);
        parts.add(d.isPdf ? bytes : await PdfTools.imagesToPdf([await prepareForPdf(bytes)]));
      }
      final pdf = await PdfTools.merge(parts);
      final f = await repo.writeTemp('${type.name}.pdf', pdf);
      if (context.mounted) await context.push('/tools/files/view', extra: f.path);
    } catch (_) {
      if (context.mounted) showSnack(context, context.l10n.somethingWrong);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final noDates = type.renewsYearly && files.isNotEmpty && files.every((d) => d.expiresOn == null);
    final header = ListTile(
      leading: files.isEmpty
          ? _Thumb(type: type, doc: null, size: 48)
          : SizedBox(
              width: 48,
              child: Icon(Icons.folder_open_outlined,
                  color: outdated ? theme.colorScheme.error : theme.colorScheme.primary)),
      title: Text(l.docLabel(type)),
      subtitle: Text(
        [
          files.isEmpty ? l.docHint(type) : l.docFileCount(files.length),
          if (noDates) l.docNoIssueDate else if (type.renewsYearly && files.isNotEmpty && !outdated) l.docRenewYearly,
        ].join('\n'),
        style: small,
      ),
      onTap: files.isEmpty ? () => _add(context, ref) : null,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (files.length > 1)
          IconButton(
            tooltip: l.docCombinePdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _combine(context, ref),
          ),
        IconButton(
          tooltip: files.isEmpty ? l.add : l.docAddAnother,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => _add(context, ref),
        ),
      ]),
    );
    return Column(children: [
      header,
      if (files.length == 1) _FileRow(doc: files.first, index: 1, count: 1),
      if (files.length > 1)
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          // [to] is already adjusted for the removed row.
          onReorderItem: (from, to) => ref.read(vaultProvider.notifier).reorder(type, from, to),
          children: [
            for (final (i, d) in files.indexed)
              _FileRow(key: ValueKey(d.path), doc: d, index: i + 1, count: files.length),
          ],
        ),
      if (files.isNotEmpty) const Divider(height: 1, indent: 16, endIndent: 16),
    ]);
  }
}

enum _Action { view, share, smaller, mask, readDetails, readDates, issueDate, validUntil, clearValidUntil, moveUp, moveDown, delete }

class _FileRow extends ConsumerWidget {
  const _FileRow({super.key, required this.doc, required this.index, required this.count});
  final VaultDoc doc;

  /// 1-based position in the slot, and the slot's file count.
  final int index;
  final int count;

  String _name(BuildContext context) => '${context.l10n.docFileN(index)} · ${doc.isPdf ? 'PDF' : 'JPG'}';

  Future<void> _run(BuildContext context, WidgetRef ref, _Action a) async {
    final d = doc;
    final repo = ref.read(vaultRepositoryProvider);
    final fileName = '${d.type.name}_$index${d.ext}';
    switch (a) {
      case _Action.view:
        final f = await repo.exportTemp(d, name: fileName);
        if (context.mounted) await context.push('/tools/files/view', extra: f.path);
      case _Action.share:
        await AppFiles.share([await repo.exportTemp(d, name: fileName)]);
      case _Action.smaller:
        final bytes = await repo.read(d);
        if (!context.mounted) return;
        if (d.isPdf) {
          await context.push('/tools/compress', extra: (name: fileName, bytes: bytes));
        } else {
          await context.push('/tools/resize', extra: bytes);
        }
      case _Action.mask:
        final bytes = await repo.read(d);
        if (context.mounted) await context.push('/tools/mask-aadhaar', extra: (bytes: bytes, isPdf: d.isPdf));
      case _Action.readDetails:
        await context.push('/ocr', extra: OcrImportArgs(doc: d));
      case _Action.readDates:
        final bytes = await repo.read(d);
        if (context.mounted) await confirmCertificateDates(context, ref, d, bytes);
      case _Action.issueDate:
        await askIssueDate(context, ref, d);
      case _Action.validUntil:
        await askValidUntil(context, ref, d);
      case _Action.clearValidUntil:
        await ref.read(vaultProvider.notifier).setValidUntil(d, null);
      case _Action.moveUp:
        await ref.read(vaultProvider.notifier).reorder(d.type, index - 1, index - 2);
      case _Action.moveDown:
        await ref.read(vaultProvider.notifier).reorder(d.type, index - 1, index);
      case _Action.delete:
        await _confirmDelete(context, ref, d, '${context.l10n.docLabel(d.type)} · ${_name(context)}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final fmt = DateFormat('d MMM yyyy', lang);
    final small = theme.textTheme.bodySmall;
    final issued = doc.issuedOn;
    final now = DateTime.now();
    return ListTile(
      contentPadding: EdgeInsets.only(left: count > 1 ? 0 : 40, right: 8),
      dense: true,
      leading: Row(mainAxisSize: MainAxisSize.min, children: [
        if (count > 1)
          ReorderableDragStartListener(
            index: index - 1,
            child: Tooltip(
              message: l.docDragToReorder,
              child: const SizedBox(width: 40, height: 40, child: Icon(Icons.drag_indicator)),
            ),
          ),
        _Thumb(type: doc.type, doc: doc, size: 40),
      ]),
      title: Text(_name(context)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(issued != null ? l.docIssuedOn(fmt.format(issued)) : l.addedOn(fmt.format(doc.addedOn)), style: small),
        if (doc.expiresOn case final e?)
          if (doc.isOutdated(now))
            Text(
                doc.validUntil != null
                    ? l.docExpiredOn(fmt.format(e))
                    : l.docIssuedBeforeFy(fmt.format(financialYearStart(now))),
                style: small?.copyWith(color: theme.colorScheme.error))
          else if (doc.expiresSoon(now))
            Text('${l.docValidTill(fmt.format(e))} · ${l.docDaysLeft(e.difference(DateUtils.dateOnly(now)).inDays)}',
                style: small?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w600))
          else
            Text(doc.validUntil != null ? l.docValidTill(fmt.format(e)) : l.docValidTillEstimate(fmt.format(e)),
                style: small),
      ]),
      onTap: () => _run(context, ref, _Action.view),
      trailing: PopupMenuButton<_Action>(
        onSelected: (a) => _run(context, ref, a),
        itemBuilder: (_) => [
          PopupMenuItem(value: _Action.view, child: Text(l.docView)),
          PopupMenuItem(value: _Action.share, child: Text(l.share)),
          PopupMenuItem(value: _Action.smaller, child: Text(l.docMakeSmaller)),
          if (doc.type == DocType.aadhaar)
            PopupMenuItem(value: _Action.mask, child: Text(l.toolMaskAadhaar)),
          if (ocrKindFor(doc.type) != null)
            PopupMenuItem(value: _Action.readDetails, child: Text(l.ocrReadIntoProfile)),
          if (doc.type.group == DocGroup.category)
            PopupMenuItem(value: _Action.readDates, child: Text(l.docReadDates)),
          if (!doc.type.imageOnly) PopupMenuItem(value: _Action.issueDate, child: Text(l.docSetIssueDate)),
          if (!doc.type.imageOnly) PopupMenuItem(value: _Action.validUntil, child: Text(l.docSetValidUntil)),
          if (doc.validUntil != null)
            PopupMenuItem(value: _Action.clearValidUntil, child: Text(l.docClearValidUntil)),
          if (index > 1) PopupMenuItem(value: _Action.moveUp, child: Text(l.docMoveUp)),
          if (index < count) PopupMenuItem(value: _Action.moveDown, child: Text(l.docMoveDown)),
          PopupMenuItem(value: _Action.delete, child: Text(l.delete)),
        ],
      ),
    );
  }
}

Future<void> askIssueDate(BuildContext context, WidgetRef ref, VaultDoc doc, {DateTime? suggested}) async {
  final today = DateUtils.dateOnly(DateTime.now());
  final date = await showDatePicker(
    context: context,
    initialDate: suggested ?? doc.issuedOn ?? today,
    firstDate: DateTime(1950),
    lastDate: today,
    helpText: context.l10n.docIssueDatePrompt,
  );
  if (date != null) await ref.read(vaultProvider.notifier).setIssuedOn(doc, date);
}

/// Dates from the certificate's text (OCR, or a PDF's text layer). Never
/// throws: an unreadable or locked file gives no dates.
Future<CertificateDates> readCertificateDates(Uint8List bytes, {required bool pdf}) async {
  try {
    final rows = pdf ? await OcrReader.readPdf(bytes) : await OcrReader.readImageBytes(bytes);
    return certificateDates(rows, DateTime.now());
  } catch (_) {
    return const CertificateDates();
  }
}

/// Reads the issue date (and any printed validity) from a newly added
/// certificate and asks the student to confirm it. Falls back to the date
/// picker, without guessing today, when nothing can be read.
Future<void> confirmCertificateDates(BuildContext context, WidgetRef ref, VaultDoc doc, Uint8List bytes) async {
  final l = context.l10n;
  final reading = readCertificateDates(bytes, pdf: doc.isPdf);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
          const SizedBox(width: 16),
          Expanded(child: Text(l.docReadingDates)),
        ]),
      ),
    ),
  );
  final found = await reading;
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop();

  final vault = ref.read(vaultProvider.notifier);
  final issued = found.issuedOn;
  if (issued == null) {
    showSnack(context, l.docIssueNotRead);
    await askIssueDate(context, ref, doc);
    final current = _current(ref, doc);
    if (found.validUntil != null && current != null) await vault.setValidUntil(current, found.validUntil);
    return;
  }
  final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.event_available_outlined),
      title: Text(l.docDatesFound),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.docIssuedOn(fmt.format(issued)), style: Theme.of(ctx).textTheme.titleMedium),
        if (found.validUntil case final v?) ...[
          const SizedBox(height: 4),
          Text(l.docFoundValidPrinted(fmt.format(v))),
        ] else if (doc.type.renewsYearly) ...[
          const SizedBox(height: 8),
          Text(l.docValidityEstimateNote, style: Theme.of(ctx).textTheme.bodySmall),
        ],
        const SizedBox(height: 12),
        Text(l.docDatesCheck, style: Theme.of(ctx).textTheme.bodySmall),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.docDatesChange)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.docDatesOk)),
      ],
    ),
  );
  if (!context.mounted) return;
  if (ok == true) {
    await vault.setIssuedOn(doc, issued);
  } else {
    await askIssueDate(context, ref, doc, suggested: issued);
  }
  final current = _current(ref, doc);
  if (found.validUntil != null && current != null) await vault.setValidUntil(current, found.validUntil);
}

/// [doc] as it is in the Vault now (its dates may have just changed).
VaultDoc? _current(WidgetRef ref, VaultDoc doc) =>
    ref.read(vaultProvider).value?[doc.type]?.where((d) => d.path == doc.path).firstOrNull;

Future<void> askValidUntil(BuildContext context, WidgetRef ref, VaultDoc doc) async {
  final today = DateUtils.dateOnly(DateTime.now());
  final date = await showDatePicker(
    context: context,
    initialDate: doc.expiresOn ?? today,
    firstDate: DateTime(2000),
    lastDate: DateTime(today.year + 30),
    helpText: context.l10n.docValidUntilPrompt,
  );
  if (date != null) await ref.read(vaultProvider.notifier).setValidUntil(doc, date);
}

class _Thumb extends ConsumerWidget {
  const _Thumb({required this.type, required this.doc, required this.size});
  final DocType type;
  final VaultDoc? doc;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final d = doc;
    Widget child;
    if (d == null) {
      child = Icon(type.imageOnly ? Icons.add_photo_alternate_outlined : Icons.note_add_outlined,
          color: theme.colorScheme.outline);
    } else if (d.isPdf) {
      child = Icon(Icons.picture_as_pdf_outlined, color: theme.colorScheme.primary);
    } else {
      child = ref.watch(vaultFileBytesProvider(d.path)).when(
            data: (b) => Image.memory(b, fit: BoxFit.cover, cacheWidth: (size * 2.5).round()),
            loading: () => const Center(
                child: SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))),
            error: (_, _) => const Icon(Icons.broken_image_outlined),
          );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, VaultDoc doc, String name) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.deleteDocTitle(name)),
      content: Text(l.deleteDocBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
      ],
    ),
  );
  if (ok == true) await ref.read(vaultProvider.notifier).remove(doc);
}

enum _Source { camera, gallery, pages, file }

/// A certificate as a photo, several photos joined into one PDF, or a PDF.
Future<({Uint8List bytes, String ext})?> pickDocument(BuildContext context) async {
  final l = context.l10n;
  final source = await showModalBottomSheet<_Source>(
    useRootNavigator: true,
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final (s, icon, label) in [
          (_Source.camera, Icons.photo_camera_outlined, l.takePhoto),
          (_Source.gallery, Icons.photo_library_outlined, l.chooseFromGallery),
          (_Source.pages, Icons.collections_outlined, l.docScanPages),
          (_Source.file, Icons.folder_open_outlined, l.docChooseFile),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(label),
            subtitle: s == _Source.pages ? Text(l.scanWithCameraHint) : null,
            onTap: () => Navigator.pop(ctx, s),
          ),
      ]),
    ),
  );
  switch (source) {
    case null:
      return null;
    case _Source.camera || _Source.gallery:
      final file = await ImagePicker().pickImage(
          source: source == _Source.camera ? ImageSource.camera : ImageSource.gallery);
      if (file == null) return null;
      final ext = p.extension(file.name).toLowerCase();
      return (bytes: await file.readAsBytes(), ext: ext.isEmpty ? '.jpg' : ext);
    case _Source.pages:
      // Android: ML Kit scanner (it finds edges and crops itself). Otherwise
      // gallery photos, each cropped to the document when its edges are clear.
      List<Uint8List>? scans;
      try {
        scans = await scanDocuments();
      } on ScannerUnavailable {
        if (Platform.isAndroid && context.mounted) showSnack(context, l.scannerUnavailable);
        final files = await ImagePicker().pickMultiImage();
        if (files.isEmpty) return null;
        final pages = <PdfPage>[];
        for (final f in files) {
          final bytes = await f.readAsBytes();
          pages.add(await applyPageEdit(bytes, PageEdit(corners: await findCorners(bytes))));
        }
        return (bytes: await PdfTools.imagesToPdf(pages), ext: '.pdf');
      }
      if (scans == null) return null;
      final pages = [for (final b in scans) await applyPageEdit(b, PageEdit.none)];
      return (bytes: await PdfTools.imagesToPdf(pages), ext: '.pdf');
    case _Source.file:
      // PDFs and photos, from the phone, Google Drive or another cloud.
      if (!context.mounted) return null;
      final f = (await pickFiles(context, const ['pdf', ...imageExtensions])).firstOrNull;
      if (f == null) return null;
      // pickFiles already named it after its content.
      if (f.name.toLowerCase().endsWith('.pdf')) return (bytes: f.bytes, ext: '.pdf');
      final image = await asReadableImage(f.bytes);
      final ext = p.extension(f.name).toLowerCase();
      return (bytes: image.bytes, ext: image.converted || ext.isEmpty ? '.jpg' : ext);
  }
}
