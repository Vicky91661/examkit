import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../autofill/data/kit_files.dart';
import '../../autofill/data/portals.dart';
import '../../autofill/presentation/portal_list_screen.dart';
import '../../exams/data/exam_repository.dart';
import '../../exams/data/exam_spec.dart';
import '../../goals/data/goals.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/profile_schema.dart';
import '../../tracker/data/application.dart';
import '../../tracker/data/tracker_repository.dart';
import '../data/feed_repository.dart';
import '../data/job.dart';
import '../data/notice.dart';
import 'notices_screen.dart';
import '../../../app/theme.dart';

DateFormat _fmt(BuildContext context) => DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);

/// Latest jobs: open and upcoming recruitments from official notices, then
/// admit cards, answer keys and results (design doc, "Latest jobs").
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  bool _myState = false;

  /// Only jobs for the student's goals; on by default once goals are set.
  bool? _goalsOnly;

  Future<void> _refresh() async {
    final l = context.l10n;
    final r = await ref.read(feedProvider.notifier).refresh();
    if (!mounted) return;
    showSnack(context, switch (r) {
      FeedUpdate.updated => l.feedUpdated,
      FeedUpdate.upToDate => l.feedUpToDate,
      FeedUpdate.notConfigured => l.feedNotConfigured,
      FeedUpdate.unreachable || FeedUpdate.failed => l.feedOffline,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final feed = ref.watch(feedProvider).value;
    final profile = ref.watch(profileProvider).value ?? const <String, String>{};
    final home = homeStateOf(profile).toLowerCase();
    final now = DateTime.now();
    final notices = feed?.notices ?? const <Notice>[];
    final goals = ref.watch(goalsProvider).value ?? const <Goal>{};
    final goalsOnly = goals.isNotEmpty && (_goalsOnly ?? true);
    bool inState(Notice n) => !_myState || home.isEmpty || n.job?.state == null || n.job!.state!.toLowerCase() == home;
    final jobs = forGoals([
      for (final n in currentJobs(notices, now))
        if (inState(n)) n,
    ], goalsOnly ? goals : const {});
    final open = [
      for (final n in jobs)
        if (jobStatus(n, now) == JobStatus.open) n,
    ];
    final upcoming = [
      for (final n in jobs)
        if (jobStatus(n, now) == JobStatus.upcoming) n,
    ];
    List<Notice> ofKind(NoticeKind k) => [
      for (final n in notices)
        if (n.kind == k) n,
    ];

    Widget list(List<Notice> items, Widget Function(Notice) card) => RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l.jobsEmpty, textAlign: TextAlign.center),
            ),
          for (final n in items) card(n),
        ],
      ),
    );

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.jobsTitle),
          actions: [
            IconButton(
              tooltip: l.goalsEdit,
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => context.push('/goals'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: '${l.jobsOpenNow} (${open.length})'),
              Tab(text: l.jobsUpcoming),
              Tab(text: l.noticeKindLabel(NoticeKind.admitCard)),
              Tab(text: l.noticeKindLabel(NoticeKind.answerKey)),
              Tab(text: l.noticeKindLabel(NoticeKind.result)),
            ],
          ),
        ),
        body: Column(
          children: [
            if (goals.isEmpty)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l.goalsAsk),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/goals'),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l.jobsOfficialOnly, style: Theme.of(context).textTheme.bodySmall),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (goals.isNotEmpty)
                      FilterChip(
                        label: Text(l.jobsMyGoals),
                        selected: goalsOnly,
                        onSelected: (v) => setState(() => _goalsOnly = v),
                      ),
                    if (home.isNotEmpty)
                      FilterChip(
                        label: Text(l.jobsMyState),
                        selected: _myState,
                        onSelected: (v) => setState(() => _myState = v),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  list(open, (n) => JobCard(notice: n)),
                  list(upcoming, (n) => JobCard(notice: n)),
                  list(ofKind(NoticeKind.admitCard), (n) => NoticeCard(notice: n)),
                  list(ofKind(NoticeKind.answerKey), (n) => NoticeCard(notice: n)),
                  list(ofKind(NoticeKind.result), (n) => NoticeCard(notice: n)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One job: who is hiring, how many posts, when it closes, whether the
/// profile fits, and the official links.
class JobCard extends ConsumerWidget {
  const JobCard({super.key, required this.notice});
  final Notice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final fmt = _fmt(context);
    final n = notice;
    final job = n.job!;
    final now = DateTime.now();
    final profile = ref.watch(profileProvider).value ?? const <String, String>{};
    final exam = n.examId == null ? null : ref.watch(examByIdProvider(n.examId!)).value;
    final catalog = ref.watch(portalCatalogProvider).value;
    final apps = ref.watch(trackerProvider).value ?? const <Application>[];
    final applied = apps.any(
      (a) =>
          a.year == n.year &&
          (n.examId != null ? a.examId == n.examId : a.examName == n.exam) &&
          a.status.index >= AppStatus.applied.index,
    );
    final status = jobStatus(n, now);
    final left = daysLeft(n, now);
    final last = n.dates[KeyDate.lastDate];
    final fit = jobFit(n, profile, presetAge: exam?.ageRule);
    final applyUri = job.applyUrl == null ? null : Uri.tryParse(job.applyUrl!);
    final feed = ref.watch(feedProvider).value;
    final canApply = status == JobStatus.open &&
        applyUri != null &&
        ((catalog?.isTrusted(applyUri) ?? false) || (feed?.allowsApply(applyUri) ?? false));

    final statusText = switch (status) {
      JobStatus.upcoming => l.jobOpensOn(fmt.format(job.applyFrom!)),
      JobStatus.open when left == 0 => l.jobLastDayToday,
      JobStatus.open when left != null => l.jobClosesIn(left),
      _ => l.jobOpen,
    };
    final soon = status == JobStatus.open && left != null && left <= 3;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.exam, style: theme.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              [job.org, if (job.posts != null) l.jobPosts(job.posts!)].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            if (job.advtNo != null)
              Text(l.jobAdvtNo(job.advtNo!), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _Chip(
                  statusText,
                  soon ? theme.colorScheme.errorContainer : theme.colorScheme.primaryContainer,
                  soon ? theme.colorScheme.onErrorContainer : theme.colorScheme.onPrimaryContainer,
                ),
                if (job.type case final t?)
                  _Chip(
                    switch (t) {
                      JobType.permanent => l.jobTypePermanent,
                      JobType.contract => l.jobTypeContract,
                      JobType.apprentice => l.jobTypeApprentice,
                    },
                    theme.colorScheme.surfaceContainerHighest,
                    theme.colorScheme.onSurface,
                  ),
                if (applied)
                  _Chip(l.jobApplied, theme.colorScheme.tertiaryContainer, theme.colorScheme.onTertiaryContainer)
                else if (fit != Fit.unknown)
                  _FitChip(fit),
              ],
            ),
            const SizedBox(height: 8),
            Text(n.title),
            if (last != null) ...[
              const SizedBox(height: 4),
              Text(l.jobLastDate(fmt.format(last)), style: theme.textTheme.bodySmall),
            ],
            if (n.updatedBy.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                l.noticeUpdatedOn(fmt.format(n.updatedBy.last.published)),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
              ),
            ],
            if (job.pay != null) ...[
              const SizedBox(height: 2),
              Text('${l.jobPay}: ${job.pay}', style: theme.textTheme.bodySmall),
            ],
            if (job.fee != null) ...[
              const SizedBox(height: 2),
              Text('${l.jobFee}: ${job.fee}', style: theme.textTheme.bodySmall),
            ],
            if (fit != Fit.unknown && !applied) ...[
              const SizedBox(height: 2),
              Text(l.fitHint, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ],
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                if (n.examId != null)
                  TextButton(onPressed: () => context.push('/exams/${n.examId}'), child: Text(l.openExamPage)),
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(n.sourceUrl), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l.noticeSource),
                ),
                if (canApply)
                  FilledButton(onPressed: () => startApplication(context, ref, n, exam), child: Text(l.jobApply)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FitChip extends StatelessWidget {
  const _FitChip(this.fit);
  final Fit fit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = Theme.of(context).colorScheme;
    return switch (fit) {
      Fit.likely => _Chip(l.fitLikely, c.secondaryContainer, c.onSecondaryContainer),
      Fit.tooYoung => _Chip(l.fitTooYoung, c.errorContainer, c.onErrorContainer),
      Fit.tooOld => _Chip(l.fitTooOld, c.errorContainer, c.onErrorContainer),
      Fit.qualification => _Chip(l.fitQualification, c.errorContainer, c.onErrorContainer),
      Fit.needDob => _Chip(l.fitNeedDob, c.surfaceContainerHighest, c.onSurface),
      Fit.unknown => const SizedBox.shrink(),
    };
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.bg, this.fg);
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
  );
}

/// Apply: a checklist (profile, kit, OTR), then the official form in the
/// portal browser with the exam set, so automatic filling uses its field
/// map, saved answers and kit files; afterwards, track the application.
Future<void> startApplication(BuildContext context, WidgetRef ref, Notice n, ExamSpec? exam) async {
  final job = n.job!;
  final profile = await ref.read(profileProvider.future);
  final kit = exam == null || exam.uploads.isEmpty ? null : await latestKitFiles(exam.id);
  if (!context.mounted) return;
  final go = await showModalBottomSheet<bool>(
    useRootNavigator: true,
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _ApplySheet(
      notice: n,
      exam: exam,
      missing: missingForApply(profile),
      kitReady: kit?.isNotEmpty,
      // Details are filled in only on the portals bundled in the app.
      canFill: ref.read(portalCatalogProvider).value?.isTrusted(Uri.tryParse(job.applyUrl!)) ?? false,
    ),
  );
  if (go != true || !context.mounted) return;

  await context.push(browseLocation(job.applyUrl!, n.exam, examId: n.examId));
  if (!context.mounted) return;

  final l = context.l10n;
  final submitted = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.applyDidSubmit),
      content: Text(l.applyDidSubmitBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.applyNotYet)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.applyYesSubmitted)),
      ],
    ),
  );
  if (submitted == null) return;
  await trackJob(ref, n, submitted: submitted);
  if (context.mounted) showSnack(context, submitted ? l.applyTrackedApplied : l.applyTrackedPlanned);
}

/// Adds the job's exam cycle to the tracker (or updates it) with the
/// notice's official dates; [submitted] marks it Applied.
Future<Application> trackJob(WidgetRef ref, Notice n, {required bool submitted}) async {
  final tracker = ref.read(trackerProvider.notifier);
  final apps = await ref.read(trackerProvider.future);
  final existing = n.examId == null
      ? apps.where((a) => a.examId == null && a.examName == n.exam && a.year == n.year).firstOrNull
      : null;
  var app = existing ?? await tracker.start(examId: n.examId, examName: n.exam, year: n.year);
  final feed = ref.read(feedProvider).value;
  if (feed != null && n.examId != null) {
    app = withOfficialDates(app, dateDiffs(app, feed.notices));
  } else {
    for (final e in n.dates.entries) {
      if (n.applyToTracker && app.dates[e.key] == null) app = app.withDate(e.key, e.value);
    }
  }
  if (submitted && app.status.index < AppStatus.applied.index) app = app.copyWith(status: AppStatus.applied);
  await tracker.save(app);
  return app;
}

class _ApplySheet extends StatelessWidget {
  const _ApplySheet({
    required this.notice,
    required this.exam,
    required this.missing,
    required this.kitReady,
    this.canFill = true,
  });
  final Notice notice;

  /// False on application sites ExamKit can open but not fill in.
  final bool canFill;
  final ExamSpec? exam;
  final List<String> missing;

  /// Null when the exam has no preset uploads to check.
  final bool? kitReady;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final names = [
      for (final k in missing)
        if (profileFieldByKey(k) case final f?) l.fieldLabel(f),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.applyChecklistTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(notice.exam, style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                names.isEmpty ? Icons.check_circle : Icons.info_outline,
                color: names.isEmpty ? AppColors.success : theme.colorScheme.tertiary,
              ),
              title: Text(names.isEmpty ? l.applyProfileReady : l.applyProfileMissing(names.join(', '))),
              trailing: names.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.go('/profile');
                      },
                      child: Text(l.applyFillProfile),
                    ),
            ),
            if (kitReady != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  kitReady! ? Icons.check_circle : Icons.info_outline,
                  color: kitReady! ? AppColors.success : theme.colorScheme.tertiary,
                ),
                title: Text(kitReady! ? l.applyKitReady : l.applyKitMissing),
                trailing: kitReady!
                    ? null
                    : TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.push('/exams/${exam!.id}/kit');
                        },
                        child: Text(l.applyMakeKit),
                      ),
              ),
            if (!canFill)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.keyboard_outlined, color: theme.colorScheme.tertiary),
                title: Text(l.applyNoAutofill),
              ),
            if (notice.job!.otr)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.how_to_reg, color: theme.colorScheme.tertiary),
                title: Text(l.applyOtrNote),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.edit_document),
              label: Text(l.applyOpenForm),
            ),
          ],
        ),
      ),
    );
  }
}
