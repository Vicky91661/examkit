import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';

class ToolInfo {
  const ToolInfo(this.title, this.subtitle, this.icon, this.route);
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;
  final IconData icon;
  final String route;
}

final tools = <ToolInfo>[
  ToolInfo((l) => l.toolFillTitle, (l) => l.toolFillSubtitle, Icons.auto_fix_high, '/tools/fill'),
  ToolInfo((l) => l.toolResize, (l) => l.toolResizeSub, Icons.photo_size_select_large, '/tools/resize'),
  ToolInfo((l) => l.toolImagesToPdf, (l) => l.toolImagesToPdfSub, Icons.document_scanner_outlined,
      '/tools/images-to-pdf'),
  ToolInfo((l) => l.toolIdCopy, (l) => l.toolIdCopySub, Icons.badge_outlined, '/tools/id-copy'),
  ToolInfo((l) => l.toolMerge, (l) => l.toolMergeSub, Icons.merge_type, '/tools/merge'),
  ToolInfo((l) => l.toolOrganise, (l) => l.toolOrganiseSub, Icons.auto_awesome_motion_outlined, '/tools/organise'),
  ToolInfo((l) => l.toolCompress, (l) => l.toolCompressSub, Icons.compress, '/tools/compress'),
  ToolInfo((l) => l.toolPdfToImages, (l) => l.toolPdfToImagesSub, Icons.image_outlined, '/tools/pdf-to-images'),
  ToolInfo((l) => l.toolPhotoSheet, (l) => l.toolPhotoSheetSub, Icons.grid_view, '/tools/photo-sheet'),
  ToolInfo((l) => l.toolAge, (l) => l.toolAgeSub, Icons.cake_outlined, '/tools/age'),
  ToolInfo((l) => l.toolMyFiles, (l) => l.toolMyFilesSub, Icons.folder_copy_outlined, '/tools/files'),
];

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.navTools), actions: [
        IconButton(
          tooltip: context.l10n.toolMyFiles,
          icon: const Icon(Icons.folder_copy_outlined),
          onPressed: () => context.go('/tools/files'),
        ),
      ]),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
        children: [for (final t in tools) ToolTile(tool: t)],
      ),
    );
  }
}

class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.tool});
  final ToolInfo tool;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(tool.route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(tool.icon, size: 30, color: theme.colorScheme.primary),
            const Spacer(),
            Text(tool.title(context.l10n), style: theme.textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(tool.subtitle(context.l10n), style: theme.textTheme.bodySmall, maxLines: 2),
          ]),
        ),
      ),
    );
  }
}
