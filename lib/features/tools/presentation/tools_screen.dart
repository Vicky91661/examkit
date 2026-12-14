import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets.dart';

enum ToolGroup { forms, photos, pdf }

class ToolInfo {
  const ToolInfo(this.title, this.subtitle, this.icon, this.route, this.group);
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;
  final IconData icon;
  final String route;
  final ToolGroup group;
}

final tools = <ToolInfo>[
  ToolInfo((l) => l.toolFillTitle, (l) => l.toolFillSubtitle, Icons.auto_fix_high, '/tools/fill', ToolGroup.forms),
  ToolInfo((l) => l.toolResize, (l) => l.toolResizeSub, Icons.photo_size_select_large, '/tools/resize',
      ToolGroup.photos),
  ToolInfo((l) => l.toolImagesToPdf, (l) => l.toolImagesToPdfSub, Icons.document_scanner_outlined,
      '/tools/images-to-pdf', ToolGroup.pdf),
  ToolInfo((l) => l.toolIdCopy, (l) => l.toolIdCopySub, Icons.badge_outlined, '/tools/id-copy', ToolGroup.photos),
  ToolInfo((l) => l.toolMerge, (l) => l.toolMergeSub, Icons.merge_type, '/tools/merge', ToolGroup.pdf),
  ToolInfo((l) => l.toolOrganise, (l) => l.toolOrganiseSub, Icons.auto_awesome_motion_outlined, '/tools/organise',
      ToolGroup.pdf),
  ToolInfo((l) => l.toolSignPdf, (l) => l.toolSignPdfSub, Icons.draw_outlined, '/tools/sign-pdf', ToolGroup.pdf),
  ToolInfo((l) => l.toolMaskAadhaar, (l) => l.toolMaskAadhaarSub, Icons.privacy_tip_outlined, '/tools/mask-aadhaar',
      ToolGroup.forms),
  ToolInfo((l) => l.toolCompress, (l) => l.toolCompressSub, Icons.compress, '/tools/compress', ToolGroup.pdf),
  ToolInfo((l) => l.toolPdfToImages, (l) => l.toolPdfToImagesSub, Icons.image_outlined, '/tools/pdf-to-images',
      ToolGroup.pdf),
  ToolInfo((l) => l.toolPhotoMaker, (l) => l.toolPhotoMakerSub, Icons.portrait_outlined, '/tools/photo-maker',
      ToolGroup.photos),
  ToolInfo((l) => l.toolPhotoSheet, (l) => l.toolPhotoSheetSub, Icons.print_outlined, '/tools/photo-sheet',
      ToolGroup.photos),
  ToolInfo((l) => l.toolSignature, (l) => l.toolSignatureSub, Icons.draw_outlined, '/tools/signature',
      ToolGroup.photos),
  ToolInfo((l) => l.toolConvert, (l) => l.toolConvertSub, Icons.transform, '/tools/convert', ToolGroup.photos),
  ToolInfo((l) => l.toolAge, (l) => l.toolAgeSub, Icons.cake_outlined, '/tools/age', ToolGroup.forms),
  ToolInfo((l) => l.toolMyFiles, (l) => l.toolMyFilesSub, Icons.folder_copy_outlined, '/tools/files',
      ToolGroup.forms),
];

String _groupTitle(AppLocalizations l, ToolGroup g) => switch (g) {
      ToolGroup.forms => l.toolsGroupForms,
      ToolGroup.photos => l.toolsGroupPhotos,
      ToolGroup.pdf => l.toolsGroupPdf,
    };

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.navTools), actions: [
        IconButton(
          tooltip: l.toolMyFiles,
          icon: const Icon(Icons.folder_copy_outlined),
          onPressed: () => context.go('/tools/files'),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          for (final g in ToolGroup.values) ...[
            SectionHeader(_groupTitle(l, g)),
            GridView.count(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [for (final t in tools) if (t.group == g) ToolTile(tool: t)],
            ),
          ],
        ],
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
    final dark = theme.brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(tool.route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconBadge(
              tool.icon,
              size: 40,
              color: switch (tool.group) {
                ToolGroup.forms => dark ? theme.colorScheme.primary : AppColors.navy,
                ToolGroup.photos => AppColors.blue,
                ToolGroup.pdf => dark ? AppColors.amber : AppColors.navy,
              },
              background: tool.group == ToolGroup.pdf && !dark ? AppColors.amberSoft : null,
            ),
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
