import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../feed/presentation/notices_screen.dart';
import '../../../l10n/labels.dart';
import '../../goals/data/goals.dart';
import '../../profile/data/profile_repository.dart';
import '../../tracker/data/application.dart';
import '../../tracker/data/tracker_repository.dart';
import '../data/exam_filter.dart';
import '../data/exam_repository.dart';
import '../data/exam_spec.dart';

/// Remembers that the student closed the "how to find an exam" card.
const _tipHiddenKey = 'examsTipHidden';

class ExamListScreen extends ConsumerStatefulWidget {
  const ExamListScreen({super.key});

  @override
  ConsumerState<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends ConsumerState<ExamListScreen> {
  final _search = TextEditingController();
  String _query = '';

  /// null = all exams, '' = all-India only, otherwise a state name.
  String? _state;
  bool _stateFromProfile = false;
  String? _group;
  bool _myGoals = false;
  bool _ageFits = false;
  bool _withSizes = false;

  /// Hidden until we know whether the student closed it before.
  bool _showTip = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted && !(p.getBool(_tipHiddenKey) ?? false)) setState(() => _showTip = true);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _setTip(bool show) async {
    setState(() => _showTip = show);
    (await SharedPreferences.getInstance()).setBool(_tipHiddenKey, !show);
  }

  void _clearAll() => setState(() {
        _search.clear();
        _query = '';
        _state = null;
        _group = null;
        _myGoals = false;
        _ageFits = false;
        _withSizes = false;
      });

  /// A short message with a button that fixes what is missing.
  void _explain(String text, String action, VoidCallback onAction) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: SnackBarAction(label: action, onPressed: onAction)));
  }

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(examListProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        // Square: the navy header continues below and curves there.
        shape: const RoundedRectangleBorder(),
        title: Text(l.navExams),
        actions: [
          HeaderIconButton(
            tooltip: context.l10n.jobsTitle,
            icon: const Icon(Icons.work_outline),
            onPressed: () => context.push('/exams/jobs'),
          ),
          const NoticesButton(),
          HeaderIconButton(
            tooltip: l.myApplications,
            icon: const Icon(Icons.fact_check_outlined),
            onPressed: () => context.push('/exams/applications'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SeamlessTop(child: exams.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l.couldNotLoadExams)),
        data: (list) => _body(context, list),
      )),
    );
  }

  Widget _body(BuildContext context, List<ExamSpec> list) {
    final l = context.l10n;
    final profile = ref.watch(profileProvider).value ?? const <String, String>{};
    final goals = ref.watch(goalsProvider).value;
    final hasDob = DateTime.tryParse(profile['dob'] ?? '') != null;

    final stateCounts = <String, int>{};
    final groupCounts = <String, int>{};
    for (final e in list) {
      if (e.state != null) stateCounts[e.state!] = (stateCounts[e.state!] ?? 0) + 1;
      groupCounts[e.group] = (groupCounts[e.group] ?? 0) + 1;
    }
    final states = stateCounts.keys.toList()..sort();
    if (!_stateFromProfile) {
      // Start on the student's own state when there are exams for it.
      final home = (profile['domicileState'] ?? '').trim().toLowerCase();
      final match = states.where((s) => s.toLowerCase() == home);
      if (match.isNotEmpty) _state = match.first;
      _stateFromProfile = true;
    }

    final filter = ExamFilter(
      query: _query,
      state: _state,
      group: _group,
      myGoals: _myGoals,
      ageFits: _ageFits,
      withSizes: _withSizes,
    );
    final goalIds = goalExamIds(
      goals ?? const {},
      examStates: {for (final e in list) if (e.state != null) e.id: e.state!},
      homeState: homeStateOf(profile),
    );
    final filtered = filterExams(list, filter, profile: profile, goalIds: goalIds);
    final groups = <String, List<ExamSpec>>{};
    for (final e in filtered) {
      groups.putIfAbsent(e.group, () => []).add(e);
    }
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        HeaderBand(children: [
          HeaderSubtitle(l.examsHeaderSub),
          const SizedBox(height: 14),
          HeaderSearch(
            hint: l.searchExams,
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
          ),
        ]),
        if (ref.watch(trackerProvider).value case final apps? when apps.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Card(
              child: switch (upcomingDates(apps, now).firstOrNull) {
                final u? => RowTile(
                    leading: const TintTile(Icons.fact_check_outlined),
                    title: l.myApplications,
                    subtitle: '${u.app.examName}\n${l.keyDateLabel(u.kind)}',
                    extra: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StatusChip(
                          l.inDays(u.daysFrom(now)),
                          tint: u.daysFrom(now) <= 7 ? Tint.rose : Tint.amber,
                        ),
                      ),
                    ),
                    onTap: () => context.push('/exams/applications'),
                  ),
                null => RowTile(
                    leading: const TintTile(Icons.fact_check_outlined),
                    title: l.myApplications,
                    subtitle: l.applicationsCount(apps.length),
                    onTap: () => context.push('/exams/applications'),
                  ),
              },
            ),
          ),
        if (_showTip)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: _HowToCard(onClose: () => _setTip(false)),
          ),
        // Filters: two pickers, then one-tap switches.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(children: [
            _PickerChip(
              icon: Icons.place_outlined,
              label: switch (_state) { null => l.examsFilterState, '' => l.examsNational, final s => s },
              selected: _state != null,
              onTap: () async {
                final picked = await _pickOne<String?>(
                  context,
                  title: l.examsFilterState,
                  hint: l.examsStateHint,
                  current: _state,
                  options: [
                    (null, l.examsAll, list.length),
                    ('', l.examsNational, list.where((e) => e.state == null).length),
                    for (final s in states) (s, s, stateCounts[s]!),
                  ],
                );
                if (picked case (final v,)) setState(() => _state = v);
              },
            ),
            _PickerChip(
              icon: Icons.category_outlined,
              label: _group ?? l.examsFilterCategory,
              selected: _group != null,
              onTap: () async {
                final names = groupCounts.keys.toList()..sort();
                final picked = await _pickOne<String?>(
                  context,
                  title: l.examsFilterCategory,
                  current: _group,
                  options: [
                    (null, l.examsAllCategories, list.length),
                    for (final g in names) (g, g, groupCounts[g]!),
                  ],
                );
                if (picked case (final v,)) setState(() => _group = v);
              },
            ),
            _ToggleChip(
              icon: Icons.flag_outlined,
              label: l.examsFilterMyGoals,
              selected: _myGoals,
              onTap: () {
                if (!_myGoals && (goals == null || goals.isEmpty)) {
                  _explain(l.examsNeedGoals, l.goalsEdit, () => context.push('/goals'));
                  return;
                }
                setState(() => _myGoals = !_myGoals);
              },
            ),
            _ToggleChip(
              icon: Icons.cake_outlined,
              label: l.examsFilterAgeFits,
              selected: _ageFits,
              onTap: () {
                if (!_ageFits && !hasDob) {
                  _explain(l.examsNeedDob, l.openProfile, () => context.go('/profile'));
                  return;
                }
                setState(() => _ageFits = !_ageFits);
              },
            ),
            _ToggleChip(
              icon: Icons.photo_size_select_large_outlined,
              label: l.examsFilterSizes,
              selected: _withSizes,
              onTap: () => setState(() => _withSizes = !_withSizes),
            ),
          ]),
        ),
        // How many are shown, and a way back to everything.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
          child: Row(children: [
            Expanded(
              child: Text(
                l.examsShowing(filtered.length, list.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            // On narrow phones the buttons go onto a second line.
            Flexible(
              flex: 2,
              child: Wrap(alignment: WrapAlignment.end, children: [
                if (filter.isActive)
                  TextButton.icon(
                    onPressed: _clearAll,
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: Text(l.examsClearFilters),
                  ),
                if (!_showTip)
                  TextButton.icon(
                    onPressed: () => _setTip(true),
                    icon: const Icon(Icons.help_outline, size: 18),
                    label: Text(l.examsHowTo),
                  ),
              ]),
            ),
          ]),
        ),
        if (filtered.isEmpty)
          Column(children: [
            EmptyHint(icon: Icons.search_off, text: '${l.examsNoMatch}\n\n${l.noExamFound}'),
            if (filter.isActive)
              FilledButton.tonalIcon(
                onPressed: _clearAll,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: Text(l.examsClearFilters),
              ),
          ]),
        for (final (gi, g) in groups.entries.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  g.key,
                  trailing: Text('${g.value.length}', style: Theme.of(context).textTheme.labelMedium),
                ),
                GroupCard(children: [
                  for (final e in g.value) _examRow(context, e, profile, _groupTints[gi % _groupTints.length]),
                ]),
              ],
            ),
          ),
      ],
    );
  }

  Widget _examRow(BuildContext context, ExamSpec e, Map<String, String> profile, Tint tint) {
    final l = context.l10n;
    final fit = ageFitFor(e, profile);
    final badges = [
      if (e.state != null && _state != e.state) StatusChip(e.state!, tint: Tint.blue),
      switch (fit) {
        AgeFit.fits => StatusChip(l.examsAgeFits, tint: Tint.green),
        AgeFit.tooOld => StatusChip(l.examsAgeOver, tint: Tint.rose),
        AgeFit.tooYoung => StatusChip(l.examsAgeUnder, tint: Tint.rose),
        AgeFit.unknown => null,
      },
    ].nonNulls.toList();
    return RowTile(
      leading: _BodyMark(e.body, tint: tint),
      title: e.name,
      subtitle: '${e.body} · ${l.uploadsCount(e.uploads.length)}',
      extra: badges.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(spacing: 6, runSpacing: 4, children: badges),
            ),
      trailing: e.verified
          ? null
          : Tooltip(
              message: l.notVerified,
              child: Icon(Icons.info_outline, size: 20, color: Theme.of(context).colorScheme.outline),
            ),
      onTap: () => context.go('/exams/${e.id}'),
    );
  }
}

/// A bottom sheet to pick one option. Returns `(value,)` when the student
/// picked one (the value itself may be null for "All"), or null when closed.
Future<(T,)?> _pickOne<T>(
  BuildContext context, {
  required String title,
  String? hint,
  required T current,
  required List<(T, String, int)> options,
}) =>
    showModalBottomSheet<(T,)>(
      context: context,
      // Above the bottom navigation bar, so no option hides behind it.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: options.length > 8 ? 0.7 : 0.5,
          maxChildSize: 0.9,
          builder: (context, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(hint, style: theme.textTheme.bodySmall),
                ),
              for (final (value, label, count) in options)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: Icon(
                    value == current ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    color: value == current ? theme.colorScheme.primary : theme.colorScheme.outline,
                  ),
                  title: Text(label),
                  trailing: Text('$count', style: theme.textTheme.labelMedium),
                  selected: value == current,
                  onTap: () => Navigator.pop(context, (value,)),
                ),
            ],
          ),
        );
      },
    );

/// A filter chip that opens a picker ("State ▾").
class _PickerChip extends StatelessWidget {
  const _PickerChip({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          avatar: Icon(icon, size: 18),
          showCheckmark: false,
          selected: selected,
          label: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, size: 18),
          ]),
          onSelected: (_) => onTap(),
        ),
      );
}

/// A filter chip that switches on and off.
class _ToggleChip extends StatelessWidget {
  const _ToggleChip({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          avatar: selected ? null : Icon(icon, size: 18),
          selected: selected,
          label: Text(label),
          onSelected: (_) => onTap(),
        ),
      );
}

/// "Find your exam in 3 steps", until the student closes it.
class _HowToCard extends StatelessWidget {
  const _HowToCard({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final (bg, fg) = Tint.indigo.colors(context);
    Widget step(int n, String text) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              child: Text('$n', style: theme.textTheme.labelSmall?.copyWith(color: bg, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: fg))),
          ]),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.lightbulb_outline, color: fg, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(l.examsTipTitle, style: theme.textTheme.titleSmall?.copyWith(color: fg))),
        ]),
        step(1, l.examsTipStep1),
        step(2, l.examsTipStep2),
        step(3, l.examsTipStep3),
        Padding(
          padding: const EdgeInsets.only(top: 8, right: 8),
          child: Text(l.examsTipOpen, style: theme.textTheme.bodySmall?.copyWith(color: fg)),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(onPressed: onClose, child: Text(l.gotIt)),
        ),
      ]),
    );
  }
}

/// Each exam group gets its own tint, in turn.
const _groupTints = [Tint.teal, Tint.indigo, Tint.amber, Tint.violet, Tint.blue, Tint.rose];

/// The conducting body's short name in a tinted square (NTA, UPSC, SSC...).
class _BodyMark extends StatelessWidget {
  const _BodyMark(this.body, {required this.tint});
  final String body;
  final Tint tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = tint.colors(context);
    final short = body.split(RegExp(r'\s+')).first;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(short, style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
