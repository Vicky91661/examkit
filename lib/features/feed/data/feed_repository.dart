import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/app_files.dart';
import '../../../core/storage/data_changes.dart';
import '../../exams/data/exam_repository.dart';
import '../../goals/data/goals.dart';
import '../../profile/data/profile_repository.dart';
import '../../tracker/data/application.dart';
import '../../tracker/data/tracker_repository.dart';
import 'notice.dart';

/// URL of the published feed JSON (same format as assets/feed/feed.json):
/// `--dart-define=FEED_URL=https://cdn.example.com/feed.json`
const feedUrl = String.fromEnvironment('FEED_URL');

enum FeedUpdate { notConfigured, unreachable, upToDate, updated, failed }

/// The newest of (downloaded copy, bundled asset). A download is parsed
/// in full before it replaces the cached copy.
class FeedRepository {
  FeedRepository(this._bundle, {http.Client? client}) : _client = client ?? http.Client();
  final AssetBundle _bundle;
  final http.Client _client;

  Future<File> _cached() async => File(p.join((await AppFiles.dir('feed')).path, 'feed.json'));

  Future<Feed> load() async {
    final bundled = Feed.parse(await _bundle.loadString('assets/feed/feed.json'));
    final f = await _cached();
    if (f.existsSync()) {
      try {
        final cached = Feed.parse(await f.readAsString());
        if (cached.version > bundled.version) return cached;
      } catch (_) {
        // A damaged cache falls back to the bundled feed.
      }
    }
    return bundled;
  }

  Future<FeedUpdate> refresh() async {
    if (feedUrl.isEmpty) return FeedUpdate.notConfigured;
    try {
      final res = await _client.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return FeedUpdate.unreachable;
      final body = utf8.decode(res.bodyBytes);
      final fresh = Feed.parse(body);
      if (fresh.version <= (await load()).version) return FeedUpdate.upToDate;
      await (await _cached()).writeAsString(body, flush: true);
      return FeedUpdate.updated;
    } on SocketException {
      return FeedUpdate.unreachable;
    } catch (_) {
      return FeedUpdate.failed;
    } finally {
      (await SharedPreferences.getInstance()).setInt('feedCheckedAt', DateTime.now().millisecondsSinceEpoch);
    }
  }

  /// Notices change faster than presets: check at most every 6 hours.
  Future<FeedUpdate?> refreshIfDue() async {
    if (feedUrl.isEmpty) return null;
    final at = (await SharedPreferences.getInstance()).getInt('feedCheckedAt') ?? 0;
    if (DateTime.now().millisecondsSinceEpoch - at < const Duration(hours: 6).inMilliseconds) return null;
    return refresh();
  }
}

final feedRepositoryProvider = Provider((ref) => FeedRepository(rootBundle));

class FeedNotifier extends AsyncNotifier<Feed> {
  @override
  Future<Feed> build() async {
    final repo = ref.read(feedRepositoryProvider);
    final feed = await repo.load();
    // Quiet background check; reload if it brought something new.
    repo.refreshIfDue().then((r) {
      if (r == FeedUpdate.updated) ref.invalidateSelf();
    });
    return feed;
  }

  Future<FeedUpdate> refresh() async {
    final r = await ref.read(feedRepositoryProvider).refresh();
    if (r == FeedUpdate.updated) ref.invalidateSelf();
    return r;
  }
}

final feedProvider = AsyncNotifierProvider<FeedNotifier, Feed>(FeedNotifier.new);

const _followKey = 'followedExams';

/// Followed exam ids, as stored (also read by the backup).
Future<Set<String>> loadFollowed() async => {...?(await SharedPreferences.getInstance()).getStringList(_followKey)};

Future<void> saveFollowed(Set<String> ids) async {
  final prefs = await SharedPreferences.getInstance();
  ids.isEmpty ? await prefs.remove(_followKey) : await prefs.setStringList(_followKey, ids.toList()..sort());
}

/// A set of strings kept in shared preferences.
class _PrefSet extends AsyncNotifier<Set<String>> {
  _PrefSet(this._key);
  final String _key;

  @override
  Future<Set<String>> build() async => {...?(await SharedPreferences.getInstance()).getStringList(_key)};

  Future<void> _set(Set<String> v) async {
    state = AsyncData(v);
    await (await SharedPreferences.getInstance()).setStringList(_key, v.toList()..sort());
  }
}

/// Exams the student follows explicitly.
class FollowNotifier extends _PrefSet {
  FollowNotifier() : super(_followKey);

  Future<void> toggle(String examId) async {
    final s = {...await future};
    s.contains(examId) ? s.remove(examId) : s.add(examId);
    await _set(s);
    await DataChanges.mark(); // part of the backup
  }
}

final followProvider = AsyncNotifierProvider<FollowNotifier, Set<String>>(FollowNotifier.new);

/// Notice ids the student has seen.
class SeenNotifier extends _PrefSet {
  SeenNotifier() : super('seenNotices');

  Future<void> markSeen(Iterable<String> ids) async {
    final s = {...await future};
    if (s.containsAll(ids)) return;
    await _set({...s, ...ids});
  }
}

final seenProvider = AsyncNotifierProvider<SeenNotifier, Set<String>>(SeenNotifier.new);

/// Followed exams: the student's choices plus every exam with an
/// unfinished application.
Set<String> effectiveFollowing(Set<String> explicit, List<Application> apps) => {
      ...explicit,
      for (final a in apps)
        if (!a.finished && a.examId != null) a.examId!,
    };

final followingProvider = Provider<Set<String>>((ref) {
  final goals = goalExamIds(
    ref.watch(goalsProvider).value ?? const {},
    examStates: {
      for (final e in ref.watch(examListProvider).value ?? const [])
        if (e.state != null) e.id: e.state!,
    },
    homeState: homeStateOf(ref.watch(profileProvider).value ?? const {}),
  );
  return effectiveFollowing(
    {...?ref.watch(followProvider).value, ...goals},
    ref.watch(trackerProvider).value ?? const [],
  );
});

/// New notices for followed exams (unseen, published in the last 30 days).
final newNoticesProvider = Provider<List<Notice>>((ref) {
  final feed = ref.watch(feedProvider).value;
  final seen = ref.watch(seenProvider).value;
  if (feed == null || seen == null) return const [];
  final now = DateTime.now();
  return [for (final n in feed.following(ref.watch(followingProvider))) if (n.isNew(seen, now)) n];
});
