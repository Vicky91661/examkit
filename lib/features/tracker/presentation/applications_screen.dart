import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../exams/data/exam_repository.dart';
import '../../exams/data/exam_spec.dart';
import '../../feed/data/feed_repository.dart';
import '../../feed/data/notice.dart';
import '../data/application.dart';
import '../data/tracker_repository.dart';
import '../../../app/theme.dart';

/// The cycle a new application for [examId] belongs to: the one the
/// official notices are about (JEE Main 2027 is applied for in 2026),
/// else this year.
int trackingYear(WidgetRef ref, String? examId) {
  final now = DateTime.now();
  final feed = ref.read(feedProvider).value;
  if (examId == null || feed == null) return now.year;
  return currentCycle(feed.notices, examId, now) ?? now.year;
}

/// Opens the application for [exam] in its current cycle, starting one if
/// needed.
Future<void> trackExam(BuildContext context, WidgetRef ref, {String? examId, required String examName}) async {
  final app = await ref
      .read(trackerProvider.notifier)
      .start(examId: examId, examName: examName, year: trackingYear(ref, examId));
  if (context.mounted) await context.push('/exams/applications/${app.id}');
}

/// "My applications": unfinished ones by their next date, then finished.
class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final exams = await ref.read(examListProvider.future);
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<Object>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ExamPicker(exams: exams),
    );
    if (!context.mounted) return;
    if (picked is ExamSpec) {
      await trackExam(context, ref, examId: picked.id, examName: picked.name);
    } else if (picked is String && picked.trim().isNotEmpty) {
      await trackExam(context, ref, examName: picked.trim());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final apps = ref.watch(trackerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.myApplications)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.trackAnExam),
      ),
      body: apps.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fact_check_outlined, size: 56, color: Theme.of(context).colorScheme.outline),
                    const SizedBox(height: 12),
                    Text(l.trackerEmpty, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          final now = DateTime.now();
          final sorted = sortedApplications(list, now);
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
            children: [for (final a in sorted) ApplicationCard(app: a, now: now)],
          );
        },
      ),
    );
  }
}

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({super.key, required this.app, required this.now});
  final Application app;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final fmt = DateFormat('d MMM', Localizations.localeOf(context).languageCode);
    final next = upcomingDates([app], now).firstOrNull;
    final days = next?.daysFrom(now);
    final urgent = days != null && days <= 3;
    return Card(
      child: ListTile(
        onTap: () => context.push('/exams/applications/${app.id}'),
        title: Text('${app.examName} · ${app.year}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _Chip(text: l.appStatusLabel(app.status), color: theme.colorScheme.secondaryContainer),
                if (app.status != AppStatus.planned)
                  _Chip(
                    text: app.feePaid ? l.feePaid : l.feeNotPaid,
                    color: app.feePaid ? AppColors.successSoft : theme.colorScheme.errorContainer,
                  ),
              ],
            ),
            if (next != null) ...[
              const SizedBox(height: 4),
              Text(
                '${l.keyDateLabel(next.kind)}: ${fmt.format(next.date)} · ${l.inDays(days!)}',
                style: TextStyle(
                  color: urgent ? theme.colorScheme.error : null,
                  fontWeight: urgent ? FontWeight.w600 : null,
                ),
              ),
            ],
            if (app.applicationNo.isNotEmpty) Text(l.appNoShort(app.applicationNo), style: theme.textTheme.bodySmall),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.black87)),
  );
}

/// Pick a catalog exam, or type the name of one that isn't listed.
class _ExamPicker extends StatefulWidget {
  const _ExamPicker({required this.exams});
  final List<ExamSpec> exams;

  @override
  State<_ExamPicker> createState() => _ExamPickerState();
}

class _ExamPickerState extends State<_ExamPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _q.toLowerCase();
    final shown = widget.exams
        .where((e) => q.isEmpty || e.name.toLowerCase().contains(q) || e.body.toLowerCase().contains(q))
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l.searchExams,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _q = v.trim()),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (_q.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l.trackOtherExam(_q)),
                      onTap: () => Navigator.pop(context, _q),
                    ),
                  for (final e in shown)
                    ListTile(
                      title: Text(e.name),
                      subtitle: Text([e.body, ?e.state].join(' · ')),
                      onTap: () => Navigator.pop(context, e),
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
