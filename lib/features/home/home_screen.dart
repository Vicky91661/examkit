import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../l10n/language_picker.dart';
import '../account/data/cloud_backup.dart';
import '../feed/data/feed_repository.dart';
import '../feed/data/job.dart';
import '../profile/data/profile_repository.dart';
import '../tools/presentation/tools_screen.dart';
import '../tracker/data/application.dart';
import '../tracker/data/tracker_repository.dart';
import '../vault/data/vault_doc.dart';
import '../vault/data/vault_repository.dart';

/// Shows the "data is only on this phone" warning (design doc: anonymous
/// users) until dismissed; it comes back after 30 days.
final _bannerDismissedProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final at = prefs.getInt('dataBannerDismissedAt');
  if (at == null) return false;
  final age = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at));
  return age.inDays < 30;
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final profile = ref.watch(profileProvider).value ?? {};
    final vault = ref.watch(vaultProvider).value ?? {};
    final dismissed = ref.watch(_bannerDismissedProvider).value ?? true;
    final hasData = profile.isNotEmpty || vault.isNotEmpty;
    final cloudOn = ref.watch(cloudBackupProvider).enabled;
    final pct = profileCompleteness(profile);
    final uploads = DocType.inGroup(DocGroup.examUploads).toList();
    final now = DateTime.now();
    final lapsing = [
      for (final t in DocType.values)
        if (vault.isOutdated(t, now) || vault.expiresSoon(t, now)) (t, vault.expiresOn(t)!, vault.isOutdated(t, now)),
    ];
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);
    final upcoming = upcomingDates(ref.watch(trackerProvider).value ?? const [], now, days: 30);
    final fresh = ref.watch(newNoticesProvider);
    final openJobs = [
      for (final n in currentJobs(ref.watch(feedProvider).value?.notices ?? const [], now))
        if (jobStatus(n, now) == JobStatus.open) n,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('ExamKit'),
        actions: [
          IconButton(
            tooltip: l.language,
            icon: const Icon(Icons.translate),
            onPressed: () => showLanguagePicker(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (hasData && !dismissed && !cloudOn)
            MaterialBanner(
              padding: const EdgeInsets.all(12),
              leading: const Icon(Icons.phone_android),
              content: Text(l.homeDataBanner),
              actions: [
                TextButton(onPressed: () => context.go('/profile/settings'), child: Text(l.backUp)),
                TextButton(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setInt('dataBannerDismissedAt', DateTime.now().millisecondsSinceEpoch);
                    ref.invalidate(_bannerDismissedProvider);
                  },
                  child: Text(l.ok),
                ),
              ],
            ),
          if (openJobs.isNotEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.work_outline),
                title: Text(l.homeJobsOpen(openJobs.length), style: theme.textTheme.titleMedium),
                subtitle: Text([for (final n in openJobs.take(3)) n.exam].join('\n')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/exams/jobs'),
              ),
            ),
          if (fresh.isNotEmpty)
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: ListTile(
                leading: Badge(label: Text('${fresh.length}'), child: const Icon(Icons.campaign_outlined)),
                title: Text(l.homeNewNotices, style: theme.textTheme.titleMedium),
                subtitle: Text(
                  [for (final n in fresh.take(3)) '${n.exam}: ${l.noticeKindLabel(n.kind)}'].join('\n'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/exams/notices'),
              ),
            ),
          if (upcoming.isNotEmpty)
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: const Icon(Icons.event_note),
                    title: Text(l.comingUp, style: theme.textTheme.titleMedium),
                    trailing: TextButton(onPressed: () => context.push('/exams/applications'), child: Text(l.seeAll)),
                  ),
                  for (final u in upcoming.take(3))
                    ListTile(
                      dense: true,
                      title: Text('${u.app.examName} · ${l.keyDateLabel(u.kind)}'),
                      subtitle: Text('${fmt.format(u.date)} · ${l.inDays(u.daysFrom(now))}'),
                      trailing: u.daysFrom(now) <= 3
                          ? Icon(Icons.priority_high, color: theme.colorScheme.error, size: 20)
                          : null,
                      onTap: () => context.push('/exams/applications/${u.app.id}'),
                    ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          if (lapsing.isNotEmpty)
            Card(
              color: theme.colorScheme.errorContainer,
              child: ListTile(
                leading: Icon(Icons.event_busy, color: theme.colorScheme.onErrorContainer),
                title: Text(l.homeCertsLapsing, style: TextStyle(color: theme.colorScheme.onErrorContainer)),
                subtitle: Text(
                  [
                    for (final (t, e, gone) in lapsing.take(3))
                      '${l.docLabel(t)}: ${gone ? l.docExpiredOn(fmt.format(e)) : l.docValidTill(fmt.format(e))}',
                  ].join('\n'),
                  style: TextStyle(color: theme.colorScheme.onErrorContainer),
                ),
                trailing: Icon(Icons.chevron_right, color: theme.colorScheme.onErrorContainer),
                onTap: () => context.go('/vault'),
              ),
            ),
          const SizedBox(height: 8),
          Card(
            color: theme.colorScheme.primaryContainer,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.go('/exams'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.auto_fix_high, size: 36, color: theme.colorScheme.onPrimaryContainer),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.homePrepareTitle, style: theme.textTheme.titleMedium),
                          Text(l.homePrepareSubtitle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatusCard(
                  title: l.navProfile,
                  value: '${(pct * 100).round()}%',
                  caption: l.homeComplete,
                  onTap: () => context.go('/profile'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatusCard(
                  title: l.navVault,
                  value: '${uploads.where(vault.has).length}/${uploads.length}',
                  caption: l.homeOriginalsAdded,
                  onTap: () => context.go('/vault'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l.quickTools, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [for (final t in tools.take(4)) ToolTile(tool: t)],
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.title, required this.value, required this.caption, required this.onTap});
  final String title, value, caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              Text(value, style: theme.textTheme.headlineSmall),
              Text(caption, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
