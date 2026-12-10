import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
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
    final theme = Theme.of(context);
    final catalog = ref.watch(portalCatalogProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.toolFillTitle)),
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
          Widget header(String t) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(t, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
              );
          Widget tile(Portal p) => ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: Text(p.name),
                subtitle: Text([if (p.state != null) p.state!, Uri.parse(p.url).host].join(' · ')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(browseLocation(p.url, p.name,
                    examId: p.exams.length == 1 ? p.exams.single : null)),
              );
          return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l.fillOnlyOfficial, style: theme.textTheme.bodySmall),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l.portalSearch,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
            if (national.isNotEmpty) header(l.portalsNational),
            for (final p in national) tile(p),
            if (byState.isNotEmpty) header(l.portalsState),
            for (final p in byState) tile(p),
            const Divider(height: 32),
            ListTile(
              leading: const Icon(Icons.add_link),
              title: Text(l.portalOpenOther),
              onTap: () => _openOther(c),
            ),
          ]);
        },
      ),
    );
  }
}
