import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';

enum ToolGroup { forms, photos, pdf }

class ToolInfo {
  const ToolInfo(this.title, this.subtitle, this.icon, this.route, this.group, this.tint);
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) subtitle;
  final IconData icon;
  final String route;
  final ToolGroup group;
  final Tint tint;
}

final tools = <ToolInfo>[
  ToolInfo((l) => l.toolFillTitle, (l) => l.toolFillSubtitle, Icons.auto_fix_high, '/tools/fill', ToolGroup.forms,
      Tint.blue),
  ToolInfo((l) => l.toolResize, (l) => l.toolResizeSub, Icons.crop, '/tools/resize', ToolGroup.photos, Tint.teal),
  ToolInfo((l) => l.toolImagesToPdf, (l) => l.toolImagesToPdfSub, Icons.document_scanner_outlined,
      '/tools/images-to-pdf', ToolGroup.pdf, Tint.amber),
  ToolInfo((l) => l.toolIdCopy, (l) => l.toolIdCopySub, Icons.badge_outlined, '/tools/id-copy', ToolGroup.photos,
      Tint.indigo),
  ToolInfo((l) => l.toolMerge, (l) => l.toolMergeSub, Icons.merge_type, '/tools/merge', ToolGroup.pdf, Tint.blue),
  ToolInfo((l) => l.toolOrganise, (l) => l.toolOrganiseSub, Icons.content_cut, '/tools/organise', ToolGroup.pdf,
      Tint.rose),
  ToolInfo((l) => l.toolSignPdf, (l) => l.toolSignPdfSub, Icons.history_edu_outlined, '/tools/sign-pdf',
      ToolGroup.pdf, Tint.violet),
  ToolInfo((l) => l.toolMaskAadhaar, (l) => l.toolMaskAadhaarSub, Icons.privacy_tip_outlined, '/tools/mask-aadhaar',
      ToolGroup.forms, Tint.indigo),
  ToolInfo((l) => l.toolCompress, (l) => l.toolCompressSub, Icons.compress, '/tools/compress', ToolGroup.pdf,
      Tint.teal),
  ToolInfo((l) => l.toolPdfToImages, (l) => l.toolPdfToImagesSub, Icons.image_outlined, '/tools/pdf-to-images',
      ToolGroup.pdf, Tint.amber),
  ToolInfo((l) => l.toolPhotoMaker, (l) => l.toolPhotoMakerSub, Icons.portrait_outlined, '/tools/photo-maker',
      ToolGroup.photos, Tint.blue),
  ToolInfo((l) => l.toolPhotoSheet, (l) => l.toolPhotoSheetSub, Icons.grid_view, '/tools/photo-sheet',
      ToolGroup.photos, Tint.amber),
  ToolInfo((l) => l.toolSignature, (l) => l.toolSignatureSub, Icons.draw_outlined, '/tools/signature',
      ToolGroup.photos, Tint.rose),
  ToolInfo((l) => l.toolConvert, (l) => l.toolConvertSub, Icons.swap_horiz, '/tools/convert', ToolGroup.photos,
      Tint.violet),
  ToolInfo((l) => l.toolAge, (l) => l.toolAgeSub, Icons.cake_outlined, '/tools/age', ToolGroup.forms, Tint.teal),
  ToolInfo((l) => l.toolMyFiles, (l) => l.toolMyFilesSub, Icons.folder_open_outlined, '/tools/files',
      ToolGroup.forms, Tint.blue),
];

String _groupTitle(AppLocalizations l, ToolGroup g) => switch (g) {
      ToolGroup.forms => l.toolsGroupForms,
      ToolGroup.photos => l.toolsGroupPhotos,
      ToolGroup.pdf => l.toolsGroupPdf,
    };

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  String _query = '';
  ToolGroup? _group;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _query.trim().toLowerCase();
    bool shown(ToolInfo t) =>
        (_group == null || t.group == _group) &&
        (q.isEmpty || t.title(l).toLowerCase().contains(q) || t.subtitle(l).toLowerCase().contains(q));
    final fill = tools.first;
    final anyShown = tools.any(shown);
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: Text(l.navTools),
        actions: [
          HeaderPillButton(
            icon: Icons.folder_open_outlined,
            label: l.toolMyFiles,
            onPressed: () => context.go('/tools/files'),
            compact: !headerFits(context, title: l.navTools, buttons: [l.toolMyFiles]),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HeaderBand(children: [
              HeaderSubtitle(l.toolsHeaderSub),
              const SizedBox(height: 14),
              HeaderSearch(hint: l.searchTools, onChanged: (v) => setState(() => _query = v)),
            ]),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(children: [
                for (final (g, label) in [
                  (null, l.toolsAll),
                  for (final g in ToolGroup.values) (g, _groupTitle(l, g)),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      showCheckmark: false,
                      selected: _group == g,
                      onSelected: (_) => setState(() => _group = g),
                    ),
                  ),
              ]),
            ),
            if (!anyShown) Padding(padding: const EdgeInsets.all(24), child: Text(l.noToolFound)),
            for (final g in ToolGroup.values)
              if (tools.any((t) => t.group == g && shown(t)))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionHeader(_groupTitle(l, g)),
                    // The most used tool gets a full-width row of its own.
                    if (g == fill.group && shown(fill)) ...[
                      Card(
                        child: RowTile(
                          leading: TintTile(fill.icon, tint: fill.tint),
                          title: fill.title(l),
                          subtitle: fill.subtitle(l),
                          extra: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: StatusChip(l.mostUsed, tint: Tint.amber),
                            ),
                          ),
                          onTap: () => context.go(fill.route),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    ToolGrid(tools: [
                      for (final t in tools)
                        if (t.group == g && t != fill && shown(t)) t,
                    ]),
                  ]),
                ),
          ],
        ),
      ),
    );
  }
}

/// Tool tiles two to a row; each row is as tall as its taller tile, so long
/// names in any language never get cut.
class ToolGrid extends StatelessWidget {
  const ToolGrid({super.key, required this.tools});
  final List<ToolInfo> tools;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < tools.length; i += 2)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: ToolTile(tool: tools[i])),
                const SizedBox(width: 10),
                Expanded(child: i + 1 < tools.length ? ToolTile(tool: tools[i + 1]) : const SizedBox()),
              ]),
            ),
          ),
      ]);
}

class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.tool});
  final ToolInfo tool;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(tool.route),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TintTile(tool.icon, tint: tool.tint),
            const SizedBox(height: 12),
            Text(tool.title(context.l10n), style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(tool.subtitle(context.l10n), style: theme.textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}
