import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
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
        title: Text(l.navExams),
        actions: [
          IconButton(
            tooltip: context.l10n.jobsTitle,
            icon: const Icon(Icons.work_outline),
            onPressed: () => context.push('/exams/jobs'),
          ),
          const NoticesButton(),
          IconButton(
            tooltip: l.myApplications,
            icon: const Icon(Icons.fact_check_outlined),
            onPressed: () => context.push('/exams/applications'),
          ),
        ],
      ),
      body: exams.when(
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
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: SearchBar(
                  hintText: l.searchExams,
                  leading: const Icon(Icons.search),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (ref.watch(trackerProvider).value case final apps? when apps.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Card(
                    child: ListTile(
                      leading: const IconBadge(Icons.fact_check_outlined),
                      title: Text(l.myApplications),
                      subtitle: Text(switch (upcomingDates(apps, DateTime.now()).firstOrNull) {
                        final u? =>
                          '${u.app.examName}: ${l.keyDateLabel(u.kind)} · ${l.inDays(u.daysFrom(DateTime.now()))}',
                        null => l.applicationsCount(apps.length),
                      }),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/exams/applications'),
                    ),
                  ),
                ),
              if (states.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
              for (final g in groups.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionHeader(g.key, padding: const EdgeInsets.fromLTRB(4, 18, 4, 6)),
                      Card(
                        child: Column(
                          children: [
                            for (final (i, e) in g.value.indexed) ...[
                              if (i > 0) const Divider(indent: 72),
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                leading: _BodyMark(e.body),
                                title: Text(
                                  e.state == null || _state == e.state ? e.name : '${e.name} · ${e.state}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                subtitle: Text('${e.body} · ${l.uploadsCount(e.uploads.length)}'),
                                trailing: e.verified
                                    ? const Icon(Icons.chevron_right)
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
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The conducting body's short name in a tinted square (NTA, UPSC, SSC...).
class _BodyMark extends StatelessWidget {
  const _BodyMark(this.body);
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final short = body.split(RegExp(r'\s+')).first;
    final fg = dark ? theme.colorScheme.primary : AppColors.navy;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fg.withValues(alpha: dark ? 0.18 : 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            short,
            style: theme.textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
