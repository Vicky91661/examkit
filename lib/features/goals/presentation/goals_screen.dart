import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../app/theme.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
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
      Goal.agriculture => Icons.agriculture_outlined,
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
    // Backup was set up (or skipped) just before, on the backup screen.
    GoRouter.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final picked = _picked ??= {...?ref.watch(goalsProvider).value};
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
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
      body: SeamlessTop(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            HeaderBand(children: [HeaderSubtitle(l.goalsHint)]),
            for (final group in GoalGroup.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SectionHeader(l.goalGroupLabel(group)),
                  _GoalGrid(children: [
                    for (final g in Goal.values)
                      if (g.group == group)
                        _GoalCard(
                          goal: g,
                          selected: picked.contains(g),
                          onTap: () => setState(() => picked.contains(g) ? picked.remove(g) : picked.add(g)),
                        ),
                  ]),
                ]),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: Padding(
          padding: EdgeInsets.zero,
          child: FilledButton(
            onPressed: picked.isEmpty ? null : () => _finish(picked),
            child: Text(picked.isEmpty ? l.goalsPickOne : l.goalsContinue(picked.length)),
          ),
        ),
      ),
    );
  }
}

/// Goal cards two to a row; a row is as tall as its taller card.
class _GoalGrid extends StatelessWidget {
  const _GoalGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < children.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: children[i]),
                const SizedBox(width: 10),
                Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
              ]),
            ),
          ),
      ]);
}

const _tints = [Tint.blue, Tint.rose, Tint.teal, Tint.indigo, Tint.violet, Tint.amber];

/// One goal as a tappable card: tinted icon and name; navy border and tick
/// when picked.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.selected, required this.onTap});
  final Goal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = theme.brightness == Brightness.dark ? scheme.primary : AppColors.navy;
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? scheme.surfaceContainerLow : theme.cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: selected ? accent : scheme.outlineVariant, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(children: [
              TintTile(goalIcon(goal), tint: _tints[goal.index % _tints.length], size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.goalLabel(goal),
                  style: theme.textTheme.labelLarge,
                  maxLines: 3,
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: accent, size: 20),
            ]),
          ),
        ),
      ),
    );
  }
}
