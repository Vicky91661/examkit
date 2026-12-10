import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cloud_backup.dart';

/// Backs up quietly when the student leaves the app, if signed in, cloud
/// backup is on and something changed. Failures are retried next time.
class CloudSync extends ConsumerStatefulWidget {
  const CloudSync({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<CloudSync> createState() => _CloudSyncState();
}

class _CloudSyncState extends ConsumerState<CloudSync> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onHide: _sync);
  }

  Future<void> _sync() async {
    if (!ref.read(cloudBackupProvider).enabled) return;
    try {
      await ref.read(cloudBackupProvider.notifier).backupNow(onlyIfChanged: true);
    } catch (_) {
      // Offline or server error: the change stays marked and is retried.
    }
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
