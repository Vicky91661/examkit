import '../vault/data/vault_doc.dart';
import '../vault/data/vault_repository.dart';

enum ReminderKind { monthBefore, weekBefore, expired }

/// One notification to schedule for a certificate slot.
class PlannedReminder {
  const PlannedReminder({required this.type, required this.kind, required this.at, required this.expiresOn});
  final DocType type;
  final ReminderKind kind;
  final DateTime at;
  final DateTime expiresOn;

  /// Stable per slot and kind, so rescheduling replaces rather than adds.
  int get id => idFor(type, kind);

  static int idFor(DocType t, ReminderKind k) => 1000 + t.index * 10 + k.index;

  @override
  String toString() => '${type.name}/${kind.name}@$at';
}

/// Reminders 30 and 7 days before each slot's expiry and the day after it,
/// at [hour] o'clock; those already past are left out. A slot's expiry is
/// its newest certificate's ([VaultFilesX.expiresOn]).
List<PlannedReminder> planReminders(VaultFiles files, DateTime now, {int hour = 10}) {
  final out = <PlannedReminder>[];
  for (final t in DocType.values) {
    final e = files.expiresOn(t);
    if (e == null) continue;
    for (final (kind, days) in [
      (ReminderKind.monthBefore, -reminderWindow.inDays),
      (ReminderKind.weekBefore, -7),
      (ReminderKind.expired, 1),
    ]) {
      final at = DateTime(e.year, e.month, e.day + days, hour);
      if (at.isAfter(now)) out.add(PlannedReminder(type: t, kind: kind, at: at, expiresOn: e));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// Every id [planReminders] can produce, to cancel stale ones.
Iterable<int> get allReminderIds sync* {
  for (final t in DocType.values) {
    for (final k in ReminderKind.values) {
      yield PlannedReminder.idFor(t, k);
    }
  }
}
