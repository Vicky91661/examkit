import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../l10n/language_picker.dart';
import '../../shared/widgets.dart';
import '../../app/theme.dart';
import '../account/data/cloud_backup.dart';
import '../feed/data/feed_repository.dart';
import '../feed/data/job.dart';
import '../goals/data/goals.dart';
import '../profile/data/profile_repository.dart';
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
    final uploads = DocType.inGroup(DocGroup.examUploads).toList();
    final now = DateTime.now();
    final lapsing = [
      for (final t in DocType.values)
        if (vault.isOutdated(t, now) || vault.expiresSoon(t, now)) (t, vault.expiresOn(t)!, vault.isOutdated(t, now)),
    ];
    final fmt = DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);
    final upcoming = upcomingDates(ref.watch(trackerProvider).value ?? const [], now, days: 30);
    final fresh = ref.watch(newNoticesProvider);
    final openJobs = forGoals([
      for (final n in currentJobs(ref.watch(feedProvider).value?.notices ?? const [], now))
        if (jobStatus(n, now) == JobStatus.open) n,
    ], ref.watch(goalsProvider).value ?? const {});

    final firstName = (profile['fullName'] ?? '').trim().split(RegExp(r'\s+')).first;
    final vaultDone = uploads.where(vault.has).length;
    final hasForYou = openJobs.isNotEmpty || fresh.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        titleSpacing: 16,
        title: const BrandTitle(),
        actions: [
          IconButton(
            tooltip: l.language,
            icon: const Icon(Icons.translate),
            onPressed: () => showLanguagePicker(context, ref),
          ),
        ],
      ),
      body: SeamlessTop(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Hero(
              greeting: firstName.isEmpty ? l.homeHelloAnon : l.homeHello(firstName),
              stats: [
                _HeroStat(
                  label: l.navProfile,
                  value: '${(pct * 100).round()}%',
                  caption: l.homeComplete,
                  progress: pct,
                  onTap: () => context.go('/profile'),
                ),
                _HeroStat(
                  // Only the four exam-form originals; certificates are
                  // optional and counted on the Vault screen.
                  label: l.docGroupExamUploads,
                  value: '$vaultDone/${uploads.length}',
                  caption: l.homeUploadsReady,
                  progress: uploads.isEmpty ? 0 : vaultDone / uploads.length,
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
                  _PrepareCard(onTap: () => context.go('/exams')),
                  if (hasForYou) ...[
                    SectionHeader(l.homeForYou),
                    if (openJobs.isNotEmpty)
                      _LinkCard(
                        icon: Icons.work_outline,
                        title: l.homeJobsOpen(openJobs.length),
                        lines: [for (final n in openJobs.take(3)) n.exam],
                        onTap: () => context.push('/exams/jobs'),
                      ),
                    if (fresh.isNotEmpty)
                      _LinkCard(
                        icon: Icons.campaign_outlined,
                        accent: true,
                        badge: '${fresh.length}',
                        title: l.homeNewNotices,
                        lines: [for (final n in fresh.take(3)) '${n.exam}: ${l.noticeKindLabel(n.kind)}'],
                        onTap: () => context.push('/exams/notices'),
                      ),
                  ],
                  if (upcoming.isNotEmpty) ...[
                    SectionHeader(l.comingUp, action: l.seeAll, onAction: () => context.push('/exams/applications')),
                    Card(
                      child: Column(
                        children: [
                          for (final (i, u) in upcoming.take(3).indexed) ...[
                            if (i > 0) const Divider(indent: 72),
                            ListTile(
                              leading: _DateChip(date: u.date, urgent: u.daysFrom(now) <= 3),
                              title: Text(u.app.examName, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text('${l.keyDateLabel(u.kind)} · ${l.inDays(u.daysFrom(now))}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/exams/applications/${u.app.id}'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  SectionHeader(l.quickTools, action: l.seeAll, onAction: () => context.go('/tools')),
                  GridView.count(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.25,
                    children: [for (final t in tools.take(4)) ToolTile(tool: t)],
                  ),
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
  final List<_HeroStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting, style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(context.l10n.homeHeroSub, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, s) in stats.indexed) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: s)],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.caption,
    required this.progress,
    required this.onTap,
  });
  final String label, value, caption;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(color: Colors.white70)),
              const SizedBox(height: 4),
              Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
              Text(caption, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress.clamp(0, 1).toDouble(),
                  minHeight: 6,
                  color: AppColors.amber,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The main action: start preparing a form.
class _PrepareCard extends StatelessWidget {
  const _PrepareCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Card(
      color: AppColors.amber,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const IconBadge(Icons.auto_fix_high, color: AppColors.navy, background: Colors.white, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.homePrepareTitle, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.navyDeep)),
                    const SizedBox(height: 2),
                    Text(
                      l.homePrepareSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.navyDeep.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, color: AppColors.navy),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card that leads to a list: icon, title, up to three lines.
class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.lines,
    required this.onTap,
    this.badge,
    this.accent = false,
  });
  final IconData icon;
  final String title;
  final List<String> lines;
  final VoidCallback onTap;
  final String? badge;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget lead = IconBadge(icon, color: accent ? AppColors.blue : null);
    if (badge != null) lead = Badge(label: Text(badge!), child: lead);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              lead,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    for (final line in lines)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '• $line',
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  Icon(icon, color: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null) Text(title!, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
                        Text(text, style: theme.textTheme.bodySmall?.copyWith(color: fg)),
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
