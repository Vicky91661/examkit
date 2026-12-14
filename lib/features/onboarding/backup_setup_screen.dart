import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/widgets.dart';
import '../account/data/cloud_backup.dart';
import '../goals/data/goals.dart';

/// Straight after sign-in: signing in alone keeps nothing safe, so this asks
/// for the backup passphrase. If the account already has a backup (a new
/// phone, or the app was reinstalled), it offers to restore that instead.
/// Skipping takes a second tap that spells out what is lost.
class BackupSetupScreen extends ConsumerStatefulWidget {
  const BackupSetupScreen({super.key});

  @override
  ConsumerState<BackupSetupScreen> createState() => _BackupSetupScreenState();
}

class _BackupSetupScreenState extends ConsumerState<BackupSetupScreen> {
  final _pass = TextEditingController();
  final _repeat = TextEditingController();
  bool _checking = true;
  bool _busy = false;
  DateTime? _remote;
  String? _error;

  CloudBackupController get _cloud => ref.read(cloudBackupProvider.notifier);

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void dispose() {
    _pass.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    DateTime? remote;
    try {
      remote = await _cloud.remoteBackupAt();
    } catch (_) {
      // Offline: offer a new backup; the first upload says if it fails.
    }
    if (mounted) setState(() { _remote = remote; _checking = false; });
  }

  /// Goals next if they were never set (a restore brings them back), else
  /// back to where the student was.
  Future<void> _next() async {
    final goals = await ref.read(goalsProvider.future);
    if (!mounted) return;
    goals == null ? context.pushReplacement('/goals?after=login') : context.pop();
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() { _busy = true; _error = null; });
    try {
      await action();
      if (!mounted) return;
      showSnack(context, done);
      await _next();
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _turnOn() {
    final l = context.l10n;
    if (_pass.text.length < 8) return setState(() => _error = l.useAtLeast8);
    if (_pass.text != _repeat.text) return setState(() => _error = l.passphrasesDontMatch);
    _run(() => _cloud.enable(_pass.text), l.backedUp);
  }

  void _restore() {
    if (_pass.text.isEmpty) return;
    _run(() => _cloud.restore(_pass.text), context.l10n.restored);
  }

  Future<void> _skip() async {
    final l = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(l.backupSkipTitle),
        content: Text(l.backupSkipBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.backupSkipConfirm)),
          FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.turnOnCloudBackup)),
        ],
      ),
    );
    if (sure == true) await _next();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final remote = _remote;
    final restoring = remote != null;
    final date = remote == null
        ? ''
        : DateFormat('d MMM yyyy, h:mm a', Localizations.localeOf(context).languageCode).format(remote.toLocal());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _skip();
      },
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 40, 24, 56),
              color: dark ? theme.colorScheme.surfaceContainer : AppColors.navy,
              child: Column(children: [
                IconBadge(restoring ? Icons.cloud_download_outlined : Icons.cloud_upload_outlined,
                    size: 72, color: AppColors.navy, background: AppColors.amber),
                const SizedBox(height: 20),
                Text(
                  restoring ? l.cloudFoundTitle : l.backupSetupTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  restoring ? l.backupSetupRestoreSub(date) : l.backupSetupSub,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _checking
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            if (!restoring) ...[
                              Text(l.passphraseWarning, style: theme.textTheme.bodySmall),
                              const SizedBox(height: 16),
                            ],
                            TextField(
                              controller: _pass,
                              obscureText: true,
                              enabled: !_busy,
                              decoration: InputDecoration(labelText: l.passphrase),
                              onSubmitted: (_) => restoring ? _restore() : null,
                            ),
                            if (!restoring) ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _repeat,
                                obscureText: true,
                                enabled: !_busy,
                                decoration: InputDecoration(labelText: l.repeatPassphrase),
                                onSubmitted: (_) => _turnOn(),
                              ),
                            ],
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                              ),
                            const SizedBox(height: 16),
                            BusyButton(
                              label: restoring ? l.restore : l.turnOnCloudBackup,
                              busy: _busy,
                              icon: restoring ? Icons.cloud_download_outlined : Icons.cloud_done_outlined,
                              onPressed: restoring ? _restore : _turnOn,
                            ),
                            const SizedBox(height: 8),
                            TextButton(onPressed: _busy ? null : _skip, child: Text(l.notNow)),
                          ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
