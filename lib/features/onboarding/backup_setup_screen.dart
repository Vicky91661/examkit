import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/design.dart';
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
  bool _show = false;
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
      builder: (ctx) {
        final (bg, fg) = Tint.amber.colors(ctx);
        return AlertDialog(
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(Icons.warning_amber_rounded, color: fg),
          ),
          title: Text(l.backupSkipTitle, textAlign: TextAlign.center),
          content: Text(l.backupSkipBody, textAlign: TextAlign.center),
          actionsOverflowDirection: VerticalDirection.down,
          actions: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.turnOnCloudBackup)),
              const SizedBox(height: 4),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.backupSkipConfirm)),
            ]),
          ],
        );
      },
    );
    if (sure == true) await _next();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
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
            HeroHeader(
              mark: const BrandLogo(size: 64),
              title: restoring ? l.cloudFoundTitle : l.backupSetupTitle,
              subtitle: restoring ? l.backupSetupRestoreSub(date) : l.backupSetupSub,
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
                              NoteBox(icon: Icons.lock_outline, text: l.passphraseWarning, tint: Tint.green),
                              const SizedBox(height: 16),
                            ],
                            TextField(
                              controller: _pass,
                              obscureText: !_show,
                              enabled: !_busy,
                              decoration: InputDecoration(
                                labelText: l.passphrase,
                                suffixIcon: IconButton(
                                  tooltip: l.showPassphrase,
                                  icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                  onPressed: () => setState(() => _show = !_show),
                                ),
                              ),
                              onSubmitted: (_) => restoring ? _restore() : null,
                            ),
                            if (!restoring) ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _repeat,
                                obscureText: !_show,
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
