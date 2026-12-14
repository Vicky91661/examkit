import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../autofill/data/saved_answers.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets.dart';
import '../../account/data/account_service.dart';
import '../../account/data/cloud_backup.dart';
import '../../goals/data/goals.dart';
import '../data/profile_repository.dart';
import '../data/profile_schema.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: Text(l.myProfile),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/profile/settings'),
          ),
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
          Widget group(List<Widget> tiles) => Card(
            child: Column(
              children: [
                for (final (i, t) in tiles.indexed) ...[if (i > 0) const Divider(indent: 72), t],
              ],
            ),
          );
          return SeamlessTop(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.percentComplete((pct * 100).round()),
                        style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 8,
                          color: AppColors.amber,
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(l.profileIntro, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        color: AppColors.amber,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          leading: const IconBadge(
                            Icons.document_scanner_outlined,
                            color: AppColors.navy,
                            background: Colors.white,
                          ),
                          title: Text(
                            l.ocrProfileCard,
                            style: theme.textTheme.titleSmall?.copyWith(color: AppColors.navyDeep),
                          ),
                          subtitle: Text(
                            l.ocrProfileCardSub,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.navyDeep.withValues(alpha: 0.8),
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_forward, color: AppColors.navy),
                          onTap: () => context.push('/ocr'),
                        ),
                      ),
                      SectionHeader(l.profileDetails),
                      group([
                        for (var i = 0; i < profileSections.length; i++)
                          Builder(
                            builder: (context) {
                              final s = profileSections[i];
                              final filled = s.fields.where((f) => values[f.key]?.isNotEmpty ?? false).length;
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                leading: _SectionRing(filled: filled, total: s.fields.length),
                                title: Text(l.sectionTitle(s), style: theme.textTheme.titleSmall),
                                subtitle: Text(l.filledOf(filled, s.fields.length)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.go('/profile/section/$i'),
                              );
                            },
                          ),
                      ]),
                      SectionHeader(l.profileMore),
                      group([
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          leading: const IconBadge(Icons.flag_outlined, color: AppColors.blue),
                          title: Text(l.goalsMine, style: theme.textTheme.titleSmall),
                          subtitle: Text(
                            goals.isEmpty
                                ? l.goalsAsk
                                : [
                                    for (final g in Goal.values)
                                      if (goals.contains(g)) l.goalLabel(g),
                                  ].join(', '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/goals'),
                        ),
                        if (ref.watch(firebaseReadyProvider))
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                            leading: IconBadge(
                              cloudOn ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined,
                              color: cloudOn ? AppColors.success : AppColors.blue,
                            ),
                            title: Text(
                              signedIn == null ? l.accountCardSignedOut : l.signedInAs(accountLabel(signedIn)),
                              style: theme.textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              signedIn == null
                                  ? l.accountCardSignedOutSub
                                  : (cloudOn ? l.cloudBackup : l.turnOnCloudBackup),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.go('/profile/account'),
                          ),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          leading: const IconBadge(Icons.bookmark_outline, color: AppColors.blue),
                          title: Text(l.savedAnswersTitle, style: theme.textTheme.titleSmall),
                          subtitle: Text(l.savedAnswersSub(savedAnswers(values).length)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/profile/answers'),
                        ),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                          leading: const IconBadge(Icons.settings_outlined),
                          title: Text(l.settings, style: theme.textTheme.titleSmall),
                          trailing: const Icon(Icons.chevron_right),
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

/// How much of one section is filled, as a ring with the count inside.
class _SectionRing extends StatelessWidget {
  const _SectionRing({required this.filled, required this.total});
  final int filled, total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = total > 0 && filled >= total;
    final color = done ? AppColors.success : (theme.brightness == Brightness.dark ? AppColors.amber : AppColors.blue);
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: total == 0 ? 0 : filled / total,
            strokeWidth: 4,
            color: color,
            backgroundColor: theme.colorScheme.outlineVariant,
          ),
          done
              ? Icon(Icons.check, size: 20, color: color)
              : Text('$filled', style: theme.textTheme.labelLarge?.copyWith(color: color)),
        ],
      ),
    );
  }
}
