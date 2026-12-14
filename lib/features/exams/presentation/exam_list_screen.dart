import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/design.dart';
import '../../../shared/widgets.dart';
import '../../feed/presentation/notices_screen.dart';
import '../../../l10n/labels.dart';
import '../../profile/data/profile_repository.dart';
import '../../tracker/data/application.dart';
import '../../tracker/data/tracker_repository.dart';
import '../data/exam_repository.dart';
import '../data/exam_spec.dart';

class ExamListScreen extends ConsumerStatefulWidget {
  const ExamListScreen({super.key});

  @override
  ConsumerState<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends ConsumerState<ExamListScreen> {
  String _query = '';

  /// null = all exams, '' = all-India only, otherwise a state name.
  String? _state;
  bool _stateFromProfile = false;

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
        data: (list) {
          final states = {
            for (final e in list)
              if (e.state != null) e.state!,
          }.toList()..sort();
          if (!_stateFromProfile) {
            // Start on the student's own state when there are exams for it.
            final home = (ref.read(profileProvider).value?['domicileState'] ?? '').trim().toLowerCase();
            final match = states.where((s) => s.toLowerCase() == home);
            if (match.isNotEmpty) _state = match.first;
            _stateFromProfile = true;
          }
          final q = _query.toLowerCase();
          final filtered = list
              .where(
                (e) => switch (_state) {
                  null => true,
                  '' => e.state == null,
                  final s => e.state == s || e.state == null,
                },
              )
              .where(
                (e) =>
                    e.name.toLowerCase().contains(q) ||
                    e.body.toLowerCase().contains(q) ||
                    (e.state?.toLowerCase().contains(q) ?? false),
              )
              .toList();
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
                HeaderSearch(hint: l.searchExams, onChanged: (v) => setState(() => _query = v)),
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
              if (states.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(
                    children: [
                      for (final (value, label) in [
                        (null, l.examsAll),
                        ('', l.examsNational),
                        for (final s in states) (s, s),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(label),
                            selected: _state == value,
                            onSelected: (_) => setState(() => _state = value),
                          ),
                        ),
                    ],
                  ),
                ),
              if (filtered.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.noExamFound)),
              for (final (gi, g) in groups.entries.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(g.key),
                      GroupCard(children: [
                        for (final e in g.value)
                          RowTile(
                            leading: _BodyMark(e.body, tint: _groupTints[gi % _groupTints.length]),
                            title: e.state == null || _state == e.state ? e.name : '${e.name} · ${e.state}',
                            subtitle: '${e.body} · ${l.uploadsCount(e.uploads.length)}',
                            trailing: e.verified
                                ? null
                                : Tooltip(
                                    message: l.notVerified,
                                    child: Icon(
                                      Icons.info_outline,
                                      size: 20,
                                      color: Theme.of(context).colorScheme.outline,
                                    ),
                                  ),
                            onTap: () => context.go('/exams/${e.id}'),
                          ),
                      ]),
                    ],
                  ),
                ),
            ],
          );
        },
      )),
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
