import 'package:shared_preferences/shared_preferences.dart';

/// Remembers when the profile or Vault last changed, so cloud backup only
/// uploads when there is something new.
class DataChanges {
  static const _key = 'dataChangedAt';

  static Future<void> mark() async =>
      (await SharedPreferences.getInstance()).setInt(_key, DateTime.now().millisecondsSinceEpoch);

  static Future<DateTime?> last() async {
    final v = (await SharedPreferences.getInstance()).getInt(_key);
    return v == null ? null : DateTime.fromMillisecondsSinceEpoch(v);
  }
}
