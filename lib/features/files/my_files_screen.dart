import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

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

class MyFilesScreen extends ConsumerWidget {
  const MyFilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final files = ref.watch(myFilesProvider);
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolMyFiles, l.toolMyFilesSub)),
      body: files.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l.somethingWrong)),
        data: (list) {
          if (list.isEmpty) return EmptyHint(icon: Icons.folder_open_outlined, text: l.noFilesYet);
          final lang = Localizations.localeOf(context).languageCode;
          final now = DateTime.now();
          String day(DateTime d) {
            final diff = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inDays;
            return diff == 0 ? l.today : diff == 1 ? l.yesterday : DateFormat('d MMMM yyyy', lang).format(d);
          }

          final children = <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(l.filesKeptNote(AppFiles.keepDays.inDays), style: Theme.of(context).textTheme.bodySmall),
            ),
          ];
          String? lastDay;
          for (final f in list) {
            final modified = f.statSync().modified;
            final d = day(modified);
            if (d != lastDay) {
              children.add(Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(d, style: Theme.of(context).textTheme.titleSmall),
              ));
              lastDay = d;
            }
            children.add(_FileTile(file: f, time: DateFormat.jm(lang).format(modified)));
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(myFilesProvider.future),
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: children),
          );
        },
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  const _FileTile({required this.file, required this.time});
  final File file;
  final String time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final name = p.basename(file.path);
    final folder = p.basename(p.dirname(file.path));
    return ListTile(
      leading: isImage(file)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.file(file, width: 44, height: 44, fit: BoxFit.cover, cacheWidth: 120),
            )
          : Icon(isPdf(file) ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined, size: 36),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('$folder · ${AppFiles.sizeLabel(file.lengthSync())} · $time'),
      onTap: isPdf(file) || isImage(file) ? () => context.push('/tools/files/view', extra: file.path) : null,
      trailing: PopupMenuButton<String>(
        onSelected: (v) async {
          switch (v) {
            case 'share':
              await AppFiles.share([file]);
            case 'save':
              final ok = await AppFiles.saveToDevice(file);
              if (ok && context.mounted) showSnack(context, l.saved);
            case 'delete':
              final yes = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.deleteFileTitle),
                  content: Text(name),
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
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'share', child: Text(l.share)),
          PopupMenuItem(value: 'save', child: Text(l.save)),
          PopupMenuItem(value: 'delete', child: Text(l.delete)),
        ],
      ),
    );
  }
}
