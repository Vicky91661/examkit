import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../app/router.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../feed/data/feed_repository.dart';
import '../feed/data/notice.dart';
import '../tracker/data/application.dart';
import '../tracker/data/tracker_repository.dart';
import '../vault/data/vault_repository.dart';
import 'application_plan.dart';
import 'expiry_plan.dart';

/// A notification to schedule.
class Note {
  const Note({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
    this.channel = NoteChannel.certificates,
  });
  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// `vault`, `app:<application id>` or `exam:<exam id>`: where a tap leads.
  final String payload;
  final NoteChannel channel;

  @override
  String toString() => '$id@$at:$title|$body';
}

enum NoteChannel { certificates, applications }

/// Opens the screen a notification [payload] points to.
void openPayload(String? payload) {
  if (payload != null && payload.startsWith('app:')) {
    appRouter.push('/exams/applications/${payload.substring(4)}');
  } else if (payload != null && payload.startsWith('exam:')) {
    appRouter.push('/exams/${payload.substring(5)}');
  } else {
    appRouter.go('/vault');
  }
}

/// Local notifications for certificates that are about to lapse. Nothing
/// leaves the phone; reminders are rescheduled whenever the Vault changes.
class ReminderService {
  ReminderService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<bool>? _init;

  static bool get _supported =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static Future<bool> _ready() => _init ??= () async {
    if (!_supported) return false;
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => openPayload(r.payload),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final payload = launch!.notificationResponse?.payload;
        WidgetsBinding.instance.addPostFrameCallback((_) => openPayload(payload));
      }
      return true;
    } catch (_) {
      return false;
    }
  }();

  /// Asks once (Android 13+, iOS). Later calls return the stored answer.
  static Future<void> _askPermissionOnce() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('notifAsked') ?? false) return;
    await prefs.setBool('notifAsked', true);
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Replaces every scheduled ExamKit reminder with [notes].
  static Future<void> sync(List<Note> notes, AppLocalizations l) async {
    if (!await _ready()) return;
    final ours = {
      ...allReminderIds,
      for (final r in await _plugin.pendingNotificationRequests())
        if (DateReminder.isApplicationId(r.id)) r.id,
    };
    for (final id in ours) {
      await _plugin.cancel(id: id);
    }
    if (notes.isEmpty) return;
    await _askPermissionOnce();
    final channels = {
      NoteChannel.certificates: NotificationDetails(
        android: AndroidNotificationDetails(
          'expiry',
          l.remindersChannel,
          channelDescription: l.remindersChannelSub,
          importance: Importance.defaultImportance,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      NoteChannel.applications: NotificationDetails(
        android: AndroidNotificationDetails(
          'dates',
          l.remindersAppChannel,
          channelDescription: l.remindersAppChannelSub,
          importance: Importance.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    };
    for (final n in notes) {
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: tz.TZDateTime.from(n.at, tz.local),
        notificationDetails: channels[n.channel]!,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.title,
        body: n.body,
        payload: n.payload,
      );
    }
  }
}

/// Notification text for certificate and application reminders.
List<Note> buildNotes(List<PlannedReminder> certs, List<DateReminder> dates, AppLocalizations l, String lang,
    {List<FeedReminder> feed = const []}) {
  final fmt = DateFormat('d MMM yyyy', lang);
  return [
    for (final r in certs)
      Note(
        id: r.id,
        at: r.at,
        title: r.kind == ReminderKind.expired
            ? l.reminderExpiredTitle(l.docLabel(r.type))
            : l.reminderSoonTitle(l.docLabel(r.type), fmt.format(r.expiresOn)),
        body: r.kind == ReminderKind.expired ? l.reminderExpiredBody(fmt.format(r.expiresOn)) : l.reminderSoonBody,
        payload: 'vault',
      ),
    for (final r in dates)
      Note(
        id: r.id,
        at: r.at,
        channel: NoteChannel.applications,
        title: l.reminderAppTitle('${r.app.examName} ${r.app.year}', l.keyDateLabel(r.kind)),
        body: switch ((r.kind, r.stage)) {
          (KeyDate.examDate, DateStage.eve) => l.reminderExamEve,
          (KeyDate.examDate, _) => l.reminderExamDay,
          (_, DateStage.early) => l.reminderAppEarly(fmt.format(r.date)),
          _ => l.reminderAppToday(fmt.format(r.date)),
        },
        payload: 'app:${r.app.id}',
      ),
    for (final r in feed)
      Note(
        id: r.id,
        at: r.at,
        channel: NoteChannel.applications,
        title: l.reminderAppTitle(r.exam, l.keyDateLabel(r.kind)),
        body: r.stage == DateStage.early ? l.reminderAppEarly(fmt.format(r.date)) : l.reminderAppToday(fmt.format(r.date)),
        payload: 'exam:${r.examId}',
      ),
  ];
}

/// Whether certificate reminders are on (default on).
class RemindersEnabled extends AsyncNotifier<bool> {
  static const _key = 'expiryReminders';

  @override
  Future<bool> build() async => (await SharedPreferences.getInstance()).getBool(_key) ?? true;

  Future<void> set(bool on) async {
    await (await SharedPreferences.getInstance()).setBool(_key, on);
    state = AsyncData(on);
  }
}

final remindersEnabledProvider = AsyncNotifierProvider<RemindersEnabled, bool>(RemindersEnabled.new);

/// Keeps scheduled reminders in step with the Vault, the setting and the
/// app language.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  String? _last;

  void _maybeSync() {
    final files = ref.read(vaultProvider).value;
    final apps = ref.read(trackerProvider).value;
    final on = ref.read(remindersEnabledProvider).value;
    final feed = ref.read(feedProvider).value;
    if (files == null || apps == null || on == null || !mounted) return;
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final notes = on
        ? buildNotes(planReminders(files, now), planApplicationReminders(apps, now), l, lang,
            feed: feed == null
                ? const []
                : planFeedReminders(followedOfficialDates(feed, ref.read(followingProvider)), apps, now))
        : const <Note>[];
    final key = '$lang|${notes.join(',')}';
    if (key == _last) return;
    _last = key;
    ReminderService.sync(notes, l);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vaultProvider, (_, _) => _maybeSync());
    ref.listen(remindersEnabledProvider, (_, _) => _maybeSync());
    ref.listen(trackerProvider, (_, _) => _maybeSync());
    ref.listen(feedProvider, (_, _) => _maybeSync());
    ref.listen(followingProvider, (_, _) => _maybeSync());
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeSync());
    return widget.child;
  }
}
