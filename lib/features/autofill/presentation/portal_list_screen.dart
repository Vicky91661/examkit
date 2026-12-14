import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../data/portals.dart';

/// Route to the in-app browser for [url]; [examId] adds that exam's kit and
/// field formats.
String browseLocation(String url, String title, {String? examId}) => Uri(
      path: '/browse',
      queryParameters: {'url': url, 'title': title, 'exam': ?examId},
    ).toString();

/// Official portals to fill applications in, national first then by state.
class PortalListScreen extends ConsumerStatefulWidget {
  const PortalListScreen({super.key});

  @override
  ConsumerState<PortalListScreen> createState() => _PortalListScreenState();
}

class _PortalListScreenState extends ConsumerState<PortalListScreen> {
  String _query = '';

  Future<void> _openOther(PortalCatalog catalog) async {
    final l = context.l10n;
    final url = await askText(
      context,
      title: l.portalOpenOther,
      okLabel: l.portalOpen,
      initial: 'https://',
      help: l.fillOnlyOfficial,
      hint: l.portalUrlHint,
      keyboard: TextInputType.url,
    );
    if (url == null || !mounted) return;
    var text = url.trim();
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    if (!catalog.isTrusted(uri)) {
      showSnack(context, l.fillOnlyOfficial);
      return;
    }
    context.push(browseLocation(uri.toString(), uri!.host));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(portalCatalogProvider);
    return Scaffold(
      appBar: AppBar(title: TitleWithSubtitle(l.toolFillTitle, l.toolFillSubtitle)),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final q = _query.toLowerCase();
          final shown = c.portals
              .where((p) =>
                  q.isEmpty ||
                  p.name.toLowerCase().contains(q) ||
                  (p.state?.toLowerCase().contains(q) ?? false) ||
                  p.exams.any((e) => e.contains(q)))
              .toList();
          final national = shown.where((p) => p.state == null).toList();
          final byState = shown.where((p) => p.state != null).toList()..sort((a, b) => a.state!.compareTo(b.state!));
          Widget tile(Portal p) => RowTile(
                leading: const TintTile(Icons.account_balance_outlined),
                title: p.name,
                subtitle: [if (p.state != null) p.state!, Uri.parse(p.url).host].join(' · '),
                onTap: () => context.push(browseLocation(p.url, p.name,
                    examId: p.exams.length == 1 ? p.exams.single : null)),
              );
          return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            const SizedBox(height: 12),
            NoteBox(icon: Icons.verified_user_outlined, text: l.fillOnlyOfficial, tint: Tint.green),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.portalSearch),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
            if (national.isNotEmpty) ...[
              SectionHeader(l.portalsNational),
              GroupCard(children: [for (final p in national) tile(p)]),
            ],
            if (byState.isNotEmpty) ...[
              SectionHeader(l.portalsState),
              GroupCard(children: [for (final p in byState) tile(p)]),
            ],
            const SizedBox(height: 12),
            Card(
              child: RowTile(
                leading: const TintTile(Icons.add_link, tint: Tint.amber),
                title: l.portalOpenOther,
                onTap: () => _openOther(c),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
