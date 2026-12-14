import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/design.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../tracker/data/application.dart';
import '../data/feed_repository.dart';
import '../data/notice.dart';

DateFormat _fmt(BuildContext context) => DateFormat('d MMM yyyy', Localizations.localeOf(context).languageCode);

/// Exam notices: the followed exams' first, then everything in the feed.
class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  /// What had been seen when the screen opened: notices stay marked "New"
  /// while it's open, and count as seen afterwards.
  Set<String>? _seenAtOpen;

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
    final feed = ref.watch(feedProvider);
    final seen = ref.watch(seenProvider).value;
    final following = ref.watch(followingProvider);
    final mine = feed.value?.following(following) ?? const <Notice>[];
    if (_seenAtOpen == null && seen != null && feed.hasValue) {
      _seenAtOpen = seen;
      final ids = [for (final n in mine) n.id];
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(seenProvider.notifier).markSeen(ids));
    }
    final now = DateTime.now();

    Widget list(List<Notice> notices, String empty) => RefreshIndicator(
      onRefresh: _refresh,
      child: notices.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(32),
              children: [Text(empty, textAlign: TextAlign.center)],
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                for (final n in notices) NoticeCard(notice: n, isNew: n.isNew(_seenAtOpen ?? const {}, now)),
              ],
            ),
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.notices),
          bottom: TabBar(tabs: [Tab(text: l.noticesFollowing), Tab(text: l.noticesAll)]),
        ),
        body: feed.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l.noticesNone)),
          data: (f) => TabBarView(
            children: [
              list(mine, l.noticesNoneFollowing),
              list(f.notices, l.noticesNone),
            ],
          ),
        ),
      ),
    );
  }
}

/// One notice: what it is, its dates and a link to the official document.
class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice, this.isNew = false, this.showExam = true});
  final Notice notice;
  final bool isNew;
  final bool showExam;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final fmt = _fmt(context);
    final n = notice;
    final dates = [
      for (final k in KeyDate.values)
        if (n.dates[k] case final d?) (k, d),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (isNew) _Tag(l.noticeNew, theme.colorScheme.primary, theme.colorScheme.onPrimary),
                _Tag(l.noticeKindLabel(n.kind), theme.colorScheme.secondaryContainer,
                    theme.colorScheme.onSecondaryContainer),
                if (n.tentative)
                  _Tag(l.noticeTentative, theme.colorScheme.tertiaryContainer, theme.colorScheme.onTertiaryContainer),
              ],
            ),
            const SizedBox(height: 8),
            if (showExam) Text(n.exam, style: theme.textTheme.titleMedium),
            Text(n.title, style: showExam ? theme.textTheme.bodyMedium : theme.textTheme.titleSmall),
            Text(l.noticePublished(fmt.format(n.published)),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
            if (dates.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final (k, d) in dates)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Row(
                    children: [
                      Expanded(child: Text(l.keyDateLabel(k), style: theme.textTheme.bodySmall)),
                      Text(fmt.format(d), style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
            ],
            if (n.note != null) ...[
              const SizedBox(height: 8),
              Text(n.note!, style: theme.textTheme.bodySmall),
            ],
            if (n.updatedBy.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(l.noticeUpdatedBy, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
              for (final u in n.updatedBy)
                Text('• ${fmt.format(u.published)}: ${u.title}', style: theme.textTheme.bodySmall),
            ],
            if (n.updatesTitle case final t?) ...[
              const SizedBox(height: 4),
              Text(l.noticeUpdates(t), style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ],
            if (n.tentative) ...[
              const SizedBox(height: 4),
              Text(l.noticeTentativeHelp, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ],
            if (!n.applyToTracker) ...[
              const SizedBox(height: 4),
              Text(l.noticeReferenceOnly, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
            ],
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                if (showExam && n.examId != null)
                  TextButton(onPressed: () => context.push('/exams/${n.examId}'), child: Text(l.openExamPage)),
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(n.sourceUrl), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l.noticeSource),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, this.bg, this.fg);
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
  );
}

/// Follow switch and the exam's notices, for the exam page.
class ExamNoticesSection extends ConsumerWidget {
  const ExamNoticesSection({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final explicit = ref.watch(followProvider).value ?? const {};
    final following = ref.watch(followingProvider);
    final viaApplication = following.contains(examId) && !explicit.contains(examId);
    final notices = ref.watch(feedProvider).value?.forExam(examId) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: SwitchListTile(
            secondary: Icon(following.contains(examId) ? Icons.notifications_active : Icons.notifications_none),
            title: Text(following.contains(examId) ? l.followingExam : l.followExam),
            subtitle: Text(viaApplication ? l.followedViaApplication : l.followHelp),
            value: following.contains(examId),
            onChanged: viaApplication ? null : (_) => ref.read(followProvider.notifier).toggle(examId),
          ),
        ),
        if (notices.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
            child: Text(l.notices, style: theme.textTheme.titleMedium),
          ),
          for (final n in notices) NoticeCard(notice: n, showExam: false),
        ],
      ],
    );
  }
}

/// Official dates the application doesn't have yet, with one button to
/// take them all. Hidden when everything matches.
class OfficialDatesCard extends ConsumerWidget {
  const OfficialDatesCard({super.key, required this.app, required this.onApply});
  final Application app;
  final ValueChanged<Application> onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider).value;
    if (feed == null) return const SizedBox.shrink();
    final diffs = dateDiffs(app, feed.notices);
    if (diffs.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final theme = Theme.of(context);
    final fmt = _fmt(context);
    final sources = {for (final d in diffs) d.official.notice.sourceUrl};
    return Card(
      color: theme.colorScheme.secondaryContainer,
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.officialDatesTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(l.officialDatesBody, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            for (final d in diffs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${l.keyDateLabel(d.kind)}: ${fmt.format(d.official.date)}'
                  '${d.mine == null ? '' : ' (${l.officialDateYours(fmt.format(d.mine!))})'}',
                ),
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                for (final url in sources)
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                    child: Text(l.noticeSource),
                  ),
                FilledButton(
                  onPressed: () {
                    onApply(withOfficialDates(app, diffs));
                    showSnack(context, l.officialDatesApplied);
                  },
                  child: Text(l.useOfficialDates),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// App bar button to the notices, with the count of new ones.
class NoticesButton extends ConsumerWidget {
  const NoticesButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(newNoticesProvider).length;
    return HeaderIconButton(
      tooltip: context.l10n.notices,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.campaign_outlined),
      ),
      onPressed: () => context.push('/exams/notices'),
    );
  }
}
