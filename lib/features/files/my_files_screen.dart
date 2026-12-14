import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../app/theme.dart';
import '../../core/storage/app_files.dart';
import '../../l10n/l10n.dart';
import '../../shared/design.dart';
import '../../shared/widgets.dart';

/// Every generated file (kits, PDFs, photos, backups), newest first.
final myFilesProvider = FutureProvider.autoDispose<List<File>>((ref) async {
  final root = await AppFiles.dir('exports');
  final files = [
    await for (final e in root.list(recursive: true))
      if (e is File) e,
  ];
  files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
  return files;
});

bool isPdf(File f) => f.path.toLowerCase().endsWith('.pdf');
bool isImage(File f) => RegExp(r'\.(jpe?g|png)$', caseSensitive: false).hasMatch(f.path);

enum _Filter { all, photos, pdfs }

class MyFilesScreen extends ConsumerStatefulWidget {
  const MyFilesScreen({super.key});

  @override
  ConsumerState<MyFilesScreen> createState() => _MyFilesScreenState();
}

class _MyFilesScreenState extends ConsumerState<MyFilesScreen> {
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final files = ref.watch(myFilesProvider);
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: TitleWithSubtitle(l.toolMyFiles, l.toolMyFilesSub),
      ),
      body: SeamlessTop(
        child: files.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l.somethingWrong)),
          data: (list) {
            final lang = Localizations.localeOf(context).languageCode;
            final now = DateTime.now();
            String day(DateTime d) {
              final diff = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inDays;
              return diff == 0 ? l.today : diff == 1 ? l.yesterday : DateFormat('d MMMM yyyy', lang).format(d);
            }

            final total = list.fold<int>(0, (n, f) => n + f.lengthSync());
            final q = _query.trim().toLowerCase();
            final shown = [
              for (final f in list)
                if ((q.isEmpty || p.basename(f.path).toLowerCase().contains(q)) &&
                    switch (_filter) {
                      _Filter.all => true,
                      _Filter.photos => isImage(f),
                      _Filter.pdfs => isPdf(f),
                    })
                  f,
            ];
            final children = <Widget>[
              HeaderBand(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.navyCard,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(children: [
                    const Icon(Icons.folder_open_outlined, color: AppColors.amber),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.filesSummary(list.length, AppFiles.sizeLabel(total)),
                            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                        Text(l.filesKeptNote(AppFiles.keepDays.inDays),
                            style: theme.textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.75))),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                HeaderSearch(hint: l.searchFiles, onChanged: (v) => setState(() => _query = v)),
              ]),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(children: [
                  for (final (f, label) in [
                    (_Filter.all, l.examsAll),
                    (_Filter.photos, l.filterPhotos),
                    (_Filter.pdfs, l.filterPdfs),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label),
                        showCheckmark: false,
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                ]),
              ),
            ];
            if (list.isEmpty) {
              children.add(EmptyHint(icon: Icons.folder_open_outlined, text: l.noFilesYet));
            }
            String? lastDay;
            for (final f in shown) {
              final modified = f.statSync().modified;
              final d = day(modified);
              if (d != lastDay) {
                children.add(Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionHeader(d),
                ));
                lastDay = d;
              }
              children.add(Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _FileTile(file: f, time: DateFormat.jm(lang).format(modified)),
              ));
            }
            return RefreshIndicator(
              onRefresh: () => ref.refresh(myFilesProvider.future),
              child: ListView(padding: const EdgeInsets.only(bottom: 24), children: children),
            );
          },
        ),
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  const _FileTile({required this.file, required this.time});
  final File file;
  final String time;

  Future<void> _delete(BuildContext context, WidgetRef ref, String name) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteFileTitle),
        content: Text('$name\n\n${l.fileDeleteNote}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
        ],
      ),
    );
    if (yes != true) return;
    await file.delete();
    ref.invalidate(myFilesProvider);
    if (context.mounted) showSnack(context, l.fileDeleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final name = p.basename(file.path);
    final folder = p.basename(p.dirname(file.path));
    final viewable = isPdf(file) || isImage(file);
    final small = ButtonStyle(
      visualDensity: VisualDensity.compact,
      minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          InkWell(
            onTap: viewable ? () => context.push('/tools/files/view', extra: file.path) : null,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              isImage(file)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Image.file(file, width: 44, height: 44, fit: BoxFit.cover, cacheWidth: 120),
                    )
                  : TintTile(
                      isPdf(file) ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined,
                      tint: isPdf(file) ? Tint.rose : Tint.grey,
                      size: 44,
                    ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text('${AppFiles.sizeLabel(file.lengthSync())} · $time', style: monoText(context)),
                ]),
              ),
              const SizedBox(width: 8),
              StatusChip(folder, tint: Tint.blue),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            TextButton.icon(
              style: small.copyWith(foregroundColor: WidgetStatePropertyAll(theme.colorScheme.error)),
              onPressed: () => _delete(context, ref, name),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l.delete),
            ),
            const Spacer(),
            IconButton(
              tooltip: l.save,
              icon: const Icon(Icons.save_alt, size: 20),
              onPressed: () async {
                final ok = await AppFiles.saveToDevice(file);
                if (ok && context.mounted) showSnack(context, l.saved);
              },
            ),
            if (viewable) ...[
              OutlinedButton.icon(
                style: small,
                onPressed: () => context.push('/tools/files/view', extra: file.path),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(l.preview),
              ),
              const SizedBox(width: 6),
            ],
            FilledButton.icon(
              style: small,
              onPressed: () => AppFiles.share([file]),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(l.share),
            ),
          ]),
        ]),
      ),
    );
  }
}
