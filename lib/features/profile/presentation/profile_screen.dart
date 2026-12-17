import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../autofill/data/saved_answers.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../app/theme.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../account/data/account_service.dart';
import '../../account/data/cloud_backup.dart';
import '../../goals/data/goals.dart';
import '../../tracker/data/tracker_repository.dart';
import '../data/profile_repository.dart';
import '../data/profile_schema.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  static const _detailsKey = 'profileDetailsOpen';

  /// "Your details" open or folded; null until read (then: open while the
  /// profile is incomplete, unless the student chose otherwise).
  bool? _detailsOpen;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted && p.containsKey(_detailsKey)) setState(() => _detailsOpen = p.getBool(_detailsKey));
    });
  }

  void _toggleDetails(bool open) {
    setState(() => _detailsOpen = !open);
    SharedPreferences.getInstance().then((p) => p.setBool(_detailsKey, !open));
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: HeaderTitle(
          l.myProfile,
          pill: HeaderPill(
            icon: Icons.smartphone,
            label: l.onPhone,
            compact: !headerFits(context, title: l.myProfile, pill: l.onPhone, iconButtons: 1),
          ),
        ),
        actions: [
          HeaderIconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/profile/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (values) {
          final pct = profileCompleteness(values);
          final theme = Theme.of(context);
          final signedIn = ref.watch(authUserProvider).value;
          final cloudOn = ref.watch(cloudBackupProvider).enabled;
          final goals = ref.watch(goalsProvider).value ?? const <Goal>{};
          final name = (values['fullName'] ?? '').trim();
          final detailsOpen = _detailsOpen ?? pct < 1;
          final apps = ref.watch(trackerProvider).value ?? const [];
          final account = signedIn == null ? '' : accountLabel(signedIn);
          return SeamlessTop(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                HeaderBand(children: [
                  if (name.isNotEmpty || account.isNotEmpty) ...[
                    Row(children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.navyCard,
                        foregroundColor: AppColors.amber,
                        child: Text(
                          (name.isNotEmpty ? name : account).characters.first.toUpperCase(),
                          style: theme.textTheme.titleLarge?.copyWith(color: AppColors.amber),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (name.isNotEmpty)
                            Text(name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                          if (account.isNotEmpty)
                            Text(account,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8))),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 14),
                  ],
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.navyCard,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(children: [
                      ProgressRing(value: pct, label: '${(pct * 100).round()}%', size: 56, onNavy: true),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                              child: Text(l.profileComplete,
                                  style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                            ),
                            Text(
                              l.fieldsOf(profileFilled(values), allProfileFields.length),
                              style: theme.textTheme.labelSmall?.copyWith(color: AppColors.amber),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          Text(l.profileIntro,
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.8))),
                        ]),
                      ),
                    ]),
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ActionBanner(
                        icon: Icons.document_scanner_outlined,
                        title: l.ocrProfileCard,
                        subtitle: l.ocrProfileCardSub,
                        onTap: () => context.push('/ocr'),
                      ),
                      // Folds away so what's below is reachable without scrolling.
                      Semantics(
                        button: true,
                        expanded: detailsOpen,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          onTap: () => _toggleDetails(detailsOpen),
                          child: SectionHeader(
                            l.profileDetails,
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text(
                                detailsOpen ? l.profileTapToEdit : l.fieldsOf(profileFilled(values), allProfileFields.length),
                                style: theme.textTheme.labelMedium,
                              ),
                              AnimatedRotation(
                                turns: detailsOpen ? 0.5 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(Icons.expand_more),
                              ),
                            ]),
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.topCenter,
                        child: !detailsOpen ? const SizedBox(width: double.infinity) : GroupCard(children: [
                        for (var i = 0; i < profileSections.length; i++)
                          Builder(
                            builder: (context) {
                              final s = profileSections[i];
                              final filled = s.fields.where((f) => values[f.key]?.isNotEmpty ?? false).length;
                              return RowTile(
                                leading: _SectionRing(filled: filled, total: s.fields.length),
                                title: l.sectionTitle(s),
                                subtitle: l.filledOf(filled, s.fields.length),
                                onTap: () => context.go('/profile/section/$i'),
                              );
                            },
                          ),
                      ])),
                      SectionHeader(l.profileActivity),
                      GroupCard(children: [
                        RowTile(
                          leading: const TintTile(Icons.assignment_outlined, tint: Tint.teal),
                          title: l.myApplications,
                          subtitle: apps.isEmpty
                              ? l.profileAppsNone
                              : l.profileAppsSub(apps.where((a) => !a.finished).length, apps.where((a) => a.finished).length),
                          onTap: () => context.push('/exams/applications'),
                        ),
                        RowTile(
                          leading: const TintTile(Icons.campaign_outlined, tint: Tint.violet),
                          title: l.notices,
                          subtitle: l.profileNoticesSub,
                          onTap: () => context.push('/exams/notices'),
                        ),
                        RowTile(
                          leading: const TintTile(Icons.folder_open_outlined, tint: Tint.blue),
                          title: l.toolMyFiles,
                          subtitle: l.profileFilesSub,
                          onTap: () => context.go('/tools/files'),
                        ),
                        RowTile(
                          leading: const TintTile(Icons.lock_outline, tint: Tint.green),
                          title: l.navVault,
                          subtitle: l.profileVaultSub,
                          onTap: () => context.go('/vault'),
                        ),
                      ]),
                      SectionHeader(l.profileMore),
                      GroupCard(children: [
                        RowTile(
                          leading: const TintTile(Icons.flag_outlined),
                          title: l.goalsMine,
                          subtitle: goals.isEmpty
                              ? l.goalsAsk
                              : [
                                  for (final g in Goal.values)
                                    if (goals.contains(g)) l.goalLabel(g),
                                ].join(', '),
                          onTap: () => context.push('/goals'),
                        ),
                        if (ref.watch(firebaseReadyProvider))
                          RowTile(
                            leading: TintTile(
                              cloudOn ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                              tint: cloudOn ? Tint.green : Tint.amber,
                            ),
                            title: signedIn == null ? l.accountCardSignedOut : l.signedInAs(account),
                            subtitle: signedIn == null ? l.accountCardSignedOutSub : (cloudOn ? l.cloudBackup : null),
                            extra: signedIn != null && !cloudOn
                                ? Text(
                                    l.turnOnCloudBackup,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.brightness == Brightness.dark ? AppColors.amber : AppColors.onAmberSoft,
                                    ),
                                  )
                                : null,
                            onTap: () => context.go('/profile/account'),
                          ),
                        RowTile(
                          leading: const TintTile(Icons.bookmark_outline, tint: Tint.indigo),
                          title: l.savedAnswersTitle,
                          subtitle: l.savedAnswersSub(savedAnswers(values).length),
                          onTap: () => context.go('/profile/answers'),
                        ),
                        RowTile(
                          leading: const TintTile(Icons.settings_outlined, tint: Tint.grey),
                          title: l.settings,
                          onTap: () => context.go('/profile/settings'),
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// How much of one section is filled: an amber ring with the count inside,
/// or a green tick when the section is done.
class _SectionRing extends StatelessWidget {
  const _SectionRing({required this.filled, required this.total});
  final int filled, total;

  @override
  Widget build(BuildContext context) {
    if (total > 0 && filled >= total) {
      final (bg, fg) = Tint.green.colors(context);
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Icon(Icons.check, size: 20, color: fg),
      );
    }
    return ProgressRing(value: total == 0 ? 0 : filled / total, label: '$filled', size: 40);
  }
}
