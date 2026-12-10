import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../app/theme.dart';
import '../../../shared/widgets.dart';
import '../../account/data/cloud_backup.dart';
import '../data/goals.dart';

IconData goalIcon(Goal g) => switch (g) {
      Goal.jee => Icons.engineering_outlined,
      Goal.neet || Goal.neetPg => Icons.medical_services_outlined,
      Goal.cuet => Icons.account_balance_outlined,
      Goal.clat || Goal.judiciary => Icons.gavel_outlined,
      Goal.cat => Icons.business_center_outlined,
      Goal.gate => Icons.precision_manufacturing_outlined,
      Goal.upsc || Goal.statePsc => Icons.account_balance,
      Goal.ssc || Goal.stateJobs => Icons.badge_outlined,
      Goal.railways => Icons.train_outlined,
      Goal.banking => Icons.savings_outlined,
      Goal.police => Icons.local_police_outlined,
      Goal.defence => Icons.military_tech_outlined,
      Goal.teaching => Icons.menu_book_outlined,
    };

/// "What are you preparing for?": one or more goals, grouped like the
/// student thinks of them. [afterLogin] is the first-time question.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key, this.afterLogin = false});
  final bool afterLogin;

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  Set<Goal>? _picked;

  Future<void> _finish(Set<Goal> goals) async {
    await ref.read(goalsProvider.notifier).set(goals);
    if (!mounted) return;
    // Signing in alone keeps nothing safe: next comes cloud backup (or the
    // offer to restore one), unless it is already on.
    final router = GoRouter.of(context);
    if (widget.afterLogin && !ref.read(cloudBackupProvider).enabled) {
      router.go('/profile/account');
    } else {
      router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final picked = _picked ??= {...?ref.watch(goalsProvider).value};
    return Scaffold(
      appBar: AppBar(
        title: Text(l.goalsTitle),
        automaticallyImplyLeading: !widget.afterLogin,
        actions: [
          if (widget.afterLogin)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.amber),
              onPressed: () => _finish(const {}),
              child: Text(l.welcomeSkip),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(l.goalsHint, style: theme.textTheme.bodyMedium),
          for (final group in GoalGroup.values) ...[
            const SizedBox(height: 22),
            SectionHeader(l.goalGroupLabel(group), padding: const EdgeInsets.fromLTRB(4, 0, 4, 10)),
            GridView.count(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.7,
              children: [
                for (final g in Goal.values)
                  if (g.group == group)
                    _GoalCard(
                      goal: g,
                      selected: picked.contains(g),
                      onTap: () => setState(() => picked.contains(g) ? picked.remove(g) : picked.add(g)),
                    ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: picked.isEmpty ? null : () => _finish(picked),
            child: Text(picked.isEmpty ? l.goalsPickOne : l.goalsContinue(picked.length)),
          ),
        ),
      ),
    );
  }
}

/// One goal as a tappable card: icon and name; amber border and tick when picked.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.selected, required this.onTap});
  final Goal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final bg = selected ? (dark ? AppColors.amber.withValues(alpha: 0.18) : AppColors.amberSoft) : theme.cardTheme.color;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? AppColors.amber : theme.colorScheme.outlineVariant, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(children: [
            IconBadge(goalIcon(goal), size: 36, color: selected && !dark ? AppColors.navy : null),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.goalLabel(goal),
                style: theme.textTheme.labelLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (selected) const Icon(Icons.check_circle, color: AppColors.amber, size: 20),
          ]),
        ),
      ),
    );
  }
}
