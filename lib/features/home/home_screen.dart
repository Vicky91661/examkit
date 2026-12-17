import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../l10n/language_picker.dart';
import '../../shared/design.dart';
import '../../shared/widgets.dart';
import '../../app/theme.dart';
import '../account/data/cloud_backup.dart';
import '../feed/data/feed_repository.dart';
import '../feed/data/job.dart';
import '../goals/data/goals.dart';
import '../profile/data/profile_repository.dart';
import '../profile/data/profile_schema.dart';
import '../tools/presentation/tools_screen.dart';
import '../tracker/data/application.dart';
import '../tracker/data/tracker_repository.dart';
import '../account/data/account_service.dart';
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

final _backupBannerDismissedProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final at = prefs.getInt('backupBannerDismissedAt');
  if (at == null) return false;
  return DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(at)).inDays < 7;
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final profile = ref.watch(profileProvider).value ?? {};
    final vault = ref.watch(vaultProvider).value ?? {};
    final dismissed = ref.watch(_bannerDismissedProvider).value ?? true;
    final hasData = profile.isNotEmpty || vault.isNotEmpty;
    final cloudOn = ref.watch(cloudBackupProvider).enabled;
    final signedIn = ref.watch(currentUidProvider) != null;
    final backupDismissed = ref.watch(_backupBannerDismissedProvider).value ?? true;
    final pct = profileCompleteness(profile);
    final uploads = DocType.essentialUploads.toList();
    final now = DateTime.now();
    final lapsing = [
      for (final t in DocType.values)
        if (vault.isOutdated(t, now) || vault.expiresSoon(t, now)) (t, vault.expiresOn(t)!, vault.isOutdated(t, now)),
    ];
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);
    final upcoming = sameDayGroups(upcomingDates(ref.watch(trackerProvider).value ?? const [], now, days: 30));
    final fresh = ref.watch(newNoticesProvider);
    final goals = ref.watch(goalsProvider).value ?? const <Goal>{};
    final openJobs = forGoals([
      for (final n in currentJobs(ref.watch(feedProvider).value?.notices ?? const [], now))
        if (jobStatus(n, now) == JobStatus.open) n,
    ], goals);

    final firstName = (profile['fullName'] ?? '').trim().split(RegExp(r'\s+')).first;
    final vaultDone = uploads.where(vault.has).length;
    final hasForYou = openJobs.isNotEmpty || fresh.isNotEmpty;

    final fits = headerFits(context,
        title: 'ExamKit', leading: 42, pill: l.onPhone, buttons: [l.toolMyFiles], iconButtons: 1);
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        titleSpacing: 16,
        title: HeaderTitle(
          'ExamKit',
          leading: const BrandLogo(),
          pill: HeaderPill(icon: Icons.smartphone, label: l.onPhone, compact: !fits),
        ),
        actions: [
          HeaderPillButton(
            icon: Icons.folder_open_outlined,
            label: l.toolMyFiles,
            onPressed: () => context.go('/tools/files'),
            compact: !fits,
          ),
          HeaderIconButton(
            tooltip: l.language,
            icon: const Icon(Icons.translate),
            onPressed: () => showLanguagePicker(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Hero(
              greeting: firstName.isEmpty ? l.homeHelloAnon : l.homeHello(firstName),
              stats: [
                HeaderStat(
                  label: l.navProfile,
                  ring: pct,
                  ringLabel: '${(pct * 100).round()}%',
                  value: pct >= 1 ? l.statComplete : l.statInProgress,
                  caption: l.statFields(profileFilled(profile), allProfileFields.length),
                  onTap: () => context.go('/profile'),
                ),
                HeaderStat(
                  // Only the four exam-form originals; certificates are
                  // optional and counted on the Vault screen.
                  label: l.docGroupExamUploads,
                  ring: uploads.isEmpty ? 0 : vaultDone / uploads.length,
                  ringLabel: '$vaultDone/${uploads.length}',
                  value: vaultDone >= uploads.length ? l.statReady : l.statLeft(uploads.length - vaultDone),
                  caption: l.homeUploadsReady,
                  onTap: () => context.go('/vault'),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Signed in without backup: signing in alone keeps
                  // nothing, so this stays until backup is on (or is
                  // dismissed for a week).
                  if (signedIn && !cloudOn && !backupDismissed)
                    _AlertCard(
                      icon: Icons.cloud_off_outlined,
                      text: l.homeNotBackedUp,
                      tone: _Tone.warn,
                      actions: [
                        TextButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setInt('backupBannerDismissedAt', DateTime.now().millisecondsSinceEpoch);
                            ref.invalidate(_backupBannerDismissedProvider);
                          },
                          child: Text(l.notNow),
                        ),
                        FilledButton(onPressed: () => context.push('/backup-setup'), child: Text(l.turnOnCloudBackup)),
                      ],
                    )
                  else if (!signedIn && hasData && !dismissed && !cloudOn)
                    _AlertCard(
                      icon: Icons.phone_android,
                      text: l.homeDataBanner,
                      tone: _Tone.warn,
                      actions: [
                        TextButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setInt('dataBannerDismissedAt', DateTime.now().millisecondsSinceEpoch);
                            ref.invalidate(_bannerDismissedProvider);
                          },
                          child: Text(l.ok),
                        ),
                        FilledButton(onPressed: () => context.go('/profile/settings'), child: Text(l.backUp)),
                      ],
                    ),
                  if (lapsing.isNotEmpty)
                    _AlertCard(
                      icon: Icons.event_busy,
                      title: l.homeCertsLapsing,
                      text: [
                        for (final (t, e, gone) in lapsing.take(3))
                          '${l.docLabel(t)}: ${gone ? l.docExpiredOn(fmt.format(e)) : l.docValidTill(fmt.format(e))}',
                      ].join('\n'),
                      tone: _Tone.danger,
                      onTap: () => context.go('/vault'),
                    ),
                  const SizedBox(height: 4),
                  ActionBanner(
                    icon: Icons.auto_fix_high,
                    title: l.homePrepareTitle,
                    subtitle: l.homePrepareSubtitle,
                    onTap: () => context.go('/exams'),
                  ),
                  if (hasForYou) ...[
                    SectionHeader(l.homeForYou, trailing: StatusChip(l.officialSourcesOnly, tint: Tint.blue)),
                    if (openJobs.isNotEmpty)
                      _LinkCard(
                        icon: Icons.work_outline,
                        title: l.homeJobsOpen(openJobs.length),
                        subtitle: goals.isEmpty
                            ? null
                            : l.homeMatchedTo([
                                for (final g in Goal.values)
                                  if (goals.contains(g)) l.goalLabel(g),
                              ].join(', ')),
                        lines: [for (final n in openJobs.take(3)) (n.exam, _host(n.sourceUrl))],
                        onTap: () => context.push('/exams/jobs'),
                      ),
                    if (fresh.isNotEmpty)
                      _LinkCard(
                        icon: Icons.campaign_outlined,
                        tint: Tint.amber,
                        badge: '${fresh.length}',
                        title: l.homeNewNotices,
                        lines: [for (final n in fresh.take(3)) ('${n.exam}: ${l.noticeKindLabel(n.kind)}', _host(n.sourceUrl))],
                        onTap: () => context.push('/exams/notices'),
                      ),
                  ],
                  if (upcoming.isNotEmpty) ...[
                    SectionHeader(l.comingUp, action: l.seeAll, onAction: () => context.push('/exams/applications')),
                    Card(
                      child: Column(
                        children: [
                          for (final (i, group) in upcoming.take(3).indexed)
                            if (group.first case final u) ...[
                            if (i > 0) const Divider(indent: 72),
                            ListTile(
                              leading: _DateChip(date: u.date, urgent: u.daysFrom(now) <= 3),
                              title: Text(u.app.examName, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(
                                  [for (final g in group) l.keyDateLabel(g.kind), l.inDays(u.daysFrom(now))].join(' · ')),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/exams/applications/${u.app.id}'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  SectionHeader(l.quickTools, action: l.seeAll, onAction: () => context.go('/tools')),
                  ToolGrid(tools: tools.take(4).toList()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The navy band under the app bar: greeting and how ready the student is.
class _Hero extends StatelessWidget {
  const _Hero({required this.greeting, required this.stats});
  final String greeting;
  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HeaderBand(children: [
      const SizedBox(height: 4),
      Text(greeting, style: theme.textTheme.displaySmall?.copyWith(color: Colors.white)),
      const SizedBox(height: 4),
      HeaderSubtitle(context.l10n.homeHeroSub),
      const SizedBox(height: 16),
      IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, s) in stats.indexed) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: s)],
        ]),
      ),
    ]);
  }
}

/// "sbi.bank.in" from a notice's address, for the line it sits on.
String _host(String url) => (Uri.tryParse(url)?.host ?? '').replaceFirst(RegExp(r'^www\.'), '');

/// A card that leads to a list: icon, title, then up to three lines, each
/// with the official website it came from.
class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.lines,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.tint = Tint.blue,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final List<(String, String)> lines;
  final VoidCallback onTap;
  final String? badge;
  final Tint tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget lead = TintTile(icon, tint: tint);
    if (badge != null) lead = Badge(label: Text(badge!), child: lead);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              lead,
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall),
                ]),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ]),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            for (final (line, host) in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(
                    child: Text('• $line',
                        style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (host.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(host,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.brightness == Brightness.dark ? theme.colorScheme.primary : AppColors.navy,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

enum _Tone { warn, danger }

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.icon, required this.text, required this.tone, this.title, this.actions, this.onTap});
  final IconData icon;
  final String? title;
  final String text;
  final _Tone tone;
  final List<Widget>? actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = switch (tone) {
      _Tone.warn => (theme.colorScheme.secondaryContainer, theme.colorScheme.onSecondaryContainer),
      _Tone.danger => (theme.colorScheme.errorContainer, theme.colorScheme.onErrorContainer),
    };
    return Card(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: fg.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, color: fg, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null) Text(title!, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
                        Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
                      ],
                    ),
                  ),
                  if (onTap != null) Icon(Icons.chevron_right, color: fg),
                ],
              ),
              if (actions != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [for (final a in actions!) Padding(padding: const EdgeInsets.only(left: 8), child: a)],
                )
              else
                const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// Day and month of a date, as a small calendar leaf.
class _DateChip extends StatelessWidget {
  const _DateChip({required this.date, required this.urgent});
  final DateTime date;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final fg = urgent
        ? theme.colorScheme.error
        : (theme.brightness == Brightness.dark ? theme.colorScheme.primary : AppColors.navy);
    return Container(
      width: 44,
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(color: fg.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${date.day}', style: theme.textTheme.titleMedium?.copyWith(color: fg, height: 1.1)),
          Text(DateFormat('MMM', lang).format(date), style: theme.textTheme.labelSmall?.copyWith(color: fg)),
        ],
      ),
    );
  }
}
