import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../autofill/data/portals.dart';
import '../../autofill/presentation/portal_list_screen.dart';
import '../../feed/presentation/notices_screen.dart';
import '../../vault/data/vault_repository.dart';
import '../../vault/presentation/vault_screen.dart' show pickDocument;
import '../data/application.dart';
import '../data/tracker_repository.dart';

/// One application: status, numbers, fee, dates, files and notes. Every
/// change is saved as it's made.
class ApplicationScreen extends ConsumerStatefulWidget {
  const ApplicationScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ApplicationScreen> createState() => _ApplicationScreenState();
}

class _ApplicationScreenState extends ConsumerState<ApplicationScreen> {
  Application? _app;
  Timer? _debounce;
  final _ctrl = <String, TextEditingController>{};
  late final TrackerNotifier _store;

  @override
  void initState() {
    super.initState();
    _store = ref.read(trackerProvider.notifier);
  }

  TextEditingController _c(String key, String value) =>
      _ctrl.putIfAbsent(key, () => TextEditingController(text: value));

  @override
  void dispose() {
    _flush();
    for (final c in _ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _flush() {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      final app = _app;
      if (app != null) _store.save(app);
    }
  }

  /// Updates now; text edits are written after a short pause.
  void _update(Application next, {bool typing = false}) {
    setState(() => _app = next);
    _debounce?.cancel();
    if (typing) {
      _debounce = Timer(const Duration(milliseconds: 600), () => _store.save(next));
    } else {
      _store.save(next);
    }
  }

  Future<void> _pickDate(KeyDate k) async {
    final app = _app!;
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: app.dates[k] ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3),
      helpText: context.l10n.keyDateLabel(k),
    );
    if (d != null) _update(app.withDate(k, d));
  }

  Future<void> _addFile() async {
    final l = context.l10n;
    final kind = await showModalBottomSheet<FileKind>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final k in FileKind.values)
              ListTile(
                leading: Icon(switch (k) {
                  FileKind.confirmation => Icons.task_outlined,
                  FileKind.feeReceipt => Icons.receipt_long_outlined,
                  FileKind.admitCard => Icons.badge_outlined,
                  FileKind.other => Icons.attach_file,
                }),
                title: Text(l.fileKindLabel(k)),
                onTap: () => Navigator.pop(ctx, k),
              ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    final picked = await pickDocument(context);
    if (picked == null || !mounted) return;
    _flush();
    await ref.read(trackerProvider.notifier).addFile(_app!, kind, picked.bytes, picked.ext);
    if (kind == FileKind.admitCard && _app!.status.index < AppStatus.admitCard.index) {
      _update(_app!.copyWith(status: AppStatus.admitCard));
    }
  }

  Future<void> _openFile(TrackerFile f, {bool share = false}) async {
    final app = _app!;
    final bytes = await ref.read(trackerRepositoryProvider).readFile(f);
    final name = '${AppFiles.safeName('${app.examName}_${app.year}_${f.kind.name}')}${f.ext}';
    final file = await ref.read(vaultRepositoryProvider).writeTemp(name, bytes);
    if (share) {
      await AppFiles.share([file]);
    } else if (mounted) {
      await context.push('/tools/files/view', extra: file.path);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteApplication),
        content: Text(l.deleteApplicationBody('${_app!.examName} ${_app!.year}')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _debounce?.cancel();
    await ref.read(trackerProvider.notifier).delete(_app!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final list = ref.watch(trackerProvider).value;
    final stored = list?.where((a) => a.id == widget.id).firstOrNull;
    // Keep local edits; take files and anything else from the store.
    if (stored != null) _app = _app == null ? stored : _app!.copyWith(files: stored.files);
    final app = _app;
    if (app == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: list == null ? const CircularProgressIndicator() : Text(l.applicationNotFound)),
      );
    }
    final lang = Localizations.localeOf(context).languageCode;
    final fmt = DateFormat('EEE, d MMM yyyy', lang);
    final portal = app.examId == null ? null : ref.watch(portalCatalogProvider).value?.forExam(app.examId!);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );

    Widget field(
      String key,
      String label,
      String value,
      Application Function(String) apply, {
      String? helper,
      bool copy = true,
      TextInputType? keyboard,
      int maxLines = 1,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        controller: _c(key, value),
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          helperMaxLines: 2,
          border: const OutlineInputBorder(),
          suffixIcon: copy
              ? IconButton(
                  tooltip: l.copy,
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    final t = _ctrl[key]!.text;
                    if (t.isEmpty) return;
                    Clipboard.setData(ClipboardData(text: t));
                    showSnack(context, l.copiedField(label));
                  },
                )
              : null,
        ),
        onChanged: (v) => _update(apply(v), typing: true),
      ),
    );

    return PopScope(
      onPopInvokedWithResult: (_, _) => _flush(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(app.examName, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) => switch (v) {
                'exam' => context.push('/exams/${app.examId}'),
                'delete' => _delete(),
                _ => null,
              },
              itemBuilder: (_) => [
                if (app.examId != null) PopupMenuItem(value: 'exam', child: Text(l.openExamPage)),
                PopupMenuItem(value: 'delete', child: Text(l.deleteApplication)),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                Text(l.applicationYear, style: theme.textTheme.bodyMedium),
                const SizedBox(width: 12),
                DropdownButton<int>(
                  value: app.year,
                  items: [
                    for (var y = now.year - 2; y <= now.year + 1; y++) DropdownMenuItem(value: y, child: Text('$y')),
                    if (app.year < now.year - 2 || app.year > now.year + 1)
                      DropdownMenuItem(value: app.year, child: Text('${app.year}')),
                  ],
                  onChanged: (y) => y == null ? null : _update(app.copyWith(year: y)),
                ),
                const Spacer(),
                if (portal != null)
                  FilledButton.tonalIcon(
                    onPressed: () => context.push(browseLocation(portal.url, portal.name, examId: app.examId)),
                    icon: const Icon(Icons.open_in_browser, size: 18),
                    label: Text(l.openPortal),
                  ),
              ],
            ),
            OfficialDatesCard(app: app, onApply: _update),
            section(l.applicationStatus),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in AppStatus.values)
                  ChoiceChip(
                    label: Text(l.appStatusLabel(s)),
                    selected: app.status == s,
                    onSelected: (_) => _update(app.copyWith(status: s)),
                  ),
              ],
            ),
            section(l.applicationNumbers),
            field('appNo', l.applicationNo, app.applicationNo, (v) => app.copyWith(applicationNo: v)),
            field(
              'regNo',
              l.registrationNo,
              app.registrationNo,
              (v) => app.copyWith(registrationNo: v),
              helper: l.registrationNoHelp,
            ),
            field(
              'hint',
              l.passwordHint,
              app.passwordHint,
              (v) => app.copyWith(passwordHint: v),
              helper: l.passwordHintHelp,
              copy: false,
            ),
            section(l.fee),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.feePaid),
              value: app.feePaid,
              onChanged: (v) => _update(app.copyWith(feePaid: v)),
            ),
            if (app.feePaid) ...[
              field(
                'feeAmt',
                l.feeAmount,
                app.feeAmount,
                (v) => app.copyWith(feeAmount: v),
                keyboard: TextInputType.number,
                copy: false,
              ),
              field('txn', l.transactionId, app.transactionId, (v) => app.copyWith(transactionId: v)),
            ],
            section(l.importantDates),
            Text(l.importantDatesHelp, style: theme.textTheme.bodySmall),
            for (final k in KeyDate.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  app.dates[k] == null
                      ? Icons.event_outlined
                      : app.dates[k]!.isBefore(today)
                      ? Icons.event_available
                      : Icons.event,
                  color: app.dates[k] != null && app.isRelevant(k) && !app.dates[k]!.isBefore(today)
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                title: Text(l.keyDateLabel(k)),
                subtitle: app.dates[k] == null
                    ? Text(l.addDate, style: TextStyle(color: theme.colorScheme.outline))
                    : Text(
                        [
                          fmt.format(app.dates[k]!),
                          if (!app.dates[k]!.isBefore(today)) l.inDays(app.dates[k]!.difference(today).inDays),
                        ].join(' · '),
                      ),
                trailing: app.dates[k] == null
                    ? null
                    : IconButton(
                        tooltip: l.delete,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => _update(app.withDate(k, null)),
                      ),
                onTap: () => _pickDate(k),
              ),
            if (app.status.index >= AppStatus.appeared.index) ...[
              section(l.kdResult),
              field('result', l.resultNote, app.result, (v) => app.copyWith(result: v), copy: false),
            ],
            section(l.applicationFiles),
            for (final f in app.files)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(f.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
                title: Text(l.fileKindLabel(f.kind)),
                subtitle: Text(DateFormat('d MMM yyyy', lang).format(f.addedOn)),
                onTap: () => _openFile(f),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    switch (v) {
                      case 'share':
                        await _openFile(f, share: true);
                      case 'delete':
                        _flush();
                        await ref.read(trackerProvider.notifier).removeFile(app, f);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'share', child: Text(l.share)),
                    PopupMenuItem(value: 'delete', child: Text(l.delete)),
                  ],
                ),
              ),
            OutlinedButton.icon(
              onPressed: _addFile,
              icon: const Icon(Icons.attach_file),
              label: Text(l.addApplicationFile),
            ),
            section(l.notes),
            field('notes', l.notes, app.notes, (v) => app.copyWith(notes: v), copy: false, maxLines: 4),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Expanded(child: Text(l.trackerPrivacy, style: theme.textTheme.bodySmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
