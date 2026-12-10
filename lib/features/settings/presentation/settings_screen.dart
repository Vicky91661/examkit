import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../feed/data/feed_repository.dart';
import '../../goals/data/goals.dart';
import '../../../core/security/app_lock.dart';
import '../../../core/security/crypto_box.dart';
import '../../../core/storage/app_files.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../l10n/language_picker.dart';
import '../../reminders/reminder_service.dart';
import '../../tracker/data/tracker_repository.dart';
import '../../../shared/widgets.dart';
import '../../account/data/cloud_backup.dart';
import '../../exams/data/exam_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../vault/data/vault_repository.dart';
import '../data/backup_service.dart';
import 'passphrase_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;
  bool? _bioAvailable;

  @override
  void initState() {
    super.initState();
    AppLockController.biometricAvailable().then((v) {
      if (mounted) setState(() => _bioAvailable = v);
    });
  }

  Future<void> _toggleLock(bool on) async {
    final lock = ref.read(appLockProvider.notifier);
    if (on) {
      final ok = await context.push<bool>('/profile/settings/set-pin');
      if (ok == true && mounted) showSnack(context, context.l10n.appLockOn);
    } else {
      await lock.disable();
    }
  }

  Future<void> _export() async {
    final pass = await askPassphrase(context, confirm: true);
    if (pass == null) return;
    setState(() => _busy = true);
    try {
      final file = await ref.read(backupServiceProvider).export(pass);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: OutputCard(file: file, title: ctx.l10n.backupReady, note: ctx.l10n.backupKeepNote),
          ),
        ),
      );
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    final f = await FilePicker.pickFile();
    if (f == null || !mounted) return;
    final pass = await askPassphrase(context, confirm: false);
    if (pass == null) return;
    setState(() => _busy = true);
    try {
      final service = ref.read(backupServiceProvider);
      final payload = await service.read(await f.xFile.readAsBytes(), pass);
      if (!mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.l10n.replaceDataTitle),
          content: Text(ctx.l10n.replaceDataBody((payload['vault'] as List).length)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ctx.l10n.restore)),
          ],
        ),
      );
      if (ok != true) return;
      await service.restore(payload);
      ref.invalidate(profileProvider);
      ref.invalidate(vaultProvider);
      ref.invalidate(trackerProvider);
      ref.invalidate(followProvider);
      ref.invalidate(goalsProvider);
      if (mounted) showSnack(context, context.l10n.restored);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteAllTitle),
        content: Text(ctx.l10n.deleteAllBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.deleteEverything),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(profileRepositoryProvider).deleteAll();
    await ref.read(vaultRepositoryProvider).deleteAll();
    await ref.read(trackerRepositoryProvider).deleteAll();
    await saveFollowed(const {});
    await saveGoals(null);
    await AppFiles.deleteExports();
    await ref.read(appLockProvider.notifier).disable();
    await KeyManager.storage.deleteAll(); // also forgets the cloud backup passphrase
    ref.invalidate(cloudBackupProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(vaultProvider);
    ref.invalidate(trackerProvider);
    ref.invalidate(followProvider);
    ref.invalidate(goalsProvider);
    if (mounted) showSnack(context, context.l10n.allDataDeleted);
  }

  Future<void> _checkSpecs() async {
    setState(() => _busy = true);
    final result = await ref.read(examRepositoryProvider).refreshFromRemote();
    ref.invalidate(examListProvider);
    if (mounted) {
      setState(() => _busy = false);
      showSnack(context, context.l10n.specUpdate(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    final theme = Theme.of(context);
    final l = context.l10n;
    Widget header(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(t, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings),
        bottom: _busy ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator()) : null,
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(l.language),
              subtitle: Text(currentLanguageName(context, ref)),
              onTap: () => showLanguagePicker(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(l.account),
              subtitle: Text(l.cloudBackup),
              onTap: () => context.go('/profile/account'),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: Text(l.remindersSetting),
              subtitle: Text(l.remindersSettingSub),
              value: ref.watch(remindersEnabledProvider).value ?? true,
              onChanged: (v) => ref.read(remindersEnabledProvider.notifier).set(v),
            ),
            header(l.secSecurity),
            SwitchListTile(
              title: Text(l.appLock),
              subtitle: Text(l.appLockSub),
              value: lock.enabled,
              onChanged: _toggleLock,
            ),
            if (lock.enabled && _bioAvailable == true)
              SwitchListTile(
                title: Text(l.unlockFingerprint),
                value: lock.biometric,
                onChanged: (v) => ref.read(appLockProvider.notifier).setBiometric(v),
              ),
            ListTile(
              leading: const Icon(Icons.enhanced_encryption_outlined),
              title: Text(l.dataEncrypted),
              subtitle: Text(l.dataEncryptedSub),
            ),
            header(l.secBackup),
            ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: Text(l.saveBackupFile),
              subtitle: Text(l.saveBackupFileSub),
              onTap: _export,
            ),
            ListTile(leading: const Icon(Icons.restore), title: Text(l.restoreBackup), onTap: _restore),
            header(l.navExams),
            ListTile(
              leading: const Icon(Icons.update),
              title: Text(l.checkExamUpdates),
              subtitle: Text(l.checkExamUpdatesSub),
              onTap: _checkSpecs,
            ),
            header(l.secPrivacy),
            ListTile(
              leading: Icon(Icons.delete_forever_outlined, color: theme.colorScheme.error),
              title: Text(l.deleteAllData, style: TextStyle(color: theme.colorScheme.error)),
              onTap: _deleteAll,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

/// Enter a new PIN twice, then turn the lock on. Pops `true` on success.
class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key});

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String? _first;
  String? _error;
  int _round = 0;

  Future<bool> _done(String pin) async {
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
        _round++;
      });
      return false; // clears the pad for the second entry
    }
    if (pin != _first) {
      setState(() {
        _first = null;
        _error = context.l10n.pinsDidNotMatch;
        _round++;
      });
      return false;
    }
    await ref.read(appLockProvider.notifier).enable(pin);
    if (mounted) context.pop(true);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.setPin)),
      body: Center(
        child: PinPad(
          key: ValueKey(_round),
          title: _first == null ? context.l10n.choosePin : context.l10n.enterPinAgain,
          error: _error,
          onComplete: _done,
        ),
      ),
    );
  }
}
