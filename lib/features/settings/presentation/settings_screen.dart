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
import '../../../shared/design.dart';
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
        useRootNavigator: true,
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
    final l = context.l10n;
    Widget toggle(bool value, ValueChanged<bool> onChanged) => Switch(value: value, onChanged: onChanged);
    final goals = ref.watch(goalsProvider).value ?? const <Goal>{};
    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings),
        bottom: _busy ? const PreferredSize(preferredSize: Size.fromHeight(4), child: LinearProgressIndicator()) : null,
      ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const SizedBox(height: 12),
            GroupCard(children: [
              RowTile(
                leading: const TintTile(Icons.account_circle_outlined),
                title: l.account,
                subtitle: l.cloudBackup,
                onTap: () => context.go('/profile/account'),
              ),
              RowTile(
                leading: const TintTile(Icons.flag_outlined, tint: Tint.violet),
                title: l.goalsMine,
                subtitle: goals.isEmpty
                    ? l.goalsAsk
                    : [
                        for (final g in Goal.values)
                          if (goals.contains(g)) l.goalLabel(g),
                      ].join(', '),
                onTap: () => context.push('/goals'),
              ),
              RowTile(
                leading: const TintTile(Icons.translate, tint: Tint.indigo),
                title: l.language,
                subtitle: currentLanguageName(context, ref),
                onTap: () => showLanguagePicker(context, ref),
              ),
              RowTile(
                leading: const TintTile(Icons.notifications_active_outlined, tint: Tint.amber),
                title: l.remindersSetting,
                subtitle: l.remindersSettingSub,
                trailing: toggle(
                  ref.watch(remindersEnabledProvider).value ?? true,
                  (v) => ref.read(remindersEnabledProvider.notifier).set(v),
                ),
              ),
            ]),
            SectionHeader(l.secSecurity),
            GroupCard(children: [
              RowTile(
                leading: const TintTile(Icons.lock_outline),
                title: l.appLock,
                subtitle: l.appLockSub,
                trailing: toggle(lock.enabled, _toggleLock),
              ),
              if (lock.enabled && _bioAvailable == true)
                RowTile(
                  leading: const TintTile(Icons.fingerprint, tint: Tint.teal),
                  title: l.unlockFingerprint,
                  trailing: toggle(lock.biometric, (v) => ref.read(appLockProvider.notifier).setBiometric(v)),
                ),
              RowTile(
                leading: const TintTile(Icons.shield_outlined, tint: Tint.green),
                title: l.dataEncrypted,
                subtitle: l.dataEncryptedSub,
              ),
            ]),
            SectionHeader(l.secBackup),
            GroupCard(children: [
              RowTile(
                leading: const TintTile(Icons.save_alt, tint: Tint.teal),
                title: l.saveBackupFile,
                subtitle: l.saveBackupFileSub,
                onTap: _export,
              ),
              RowTile(
                leading: const TintTile(Icons.restore, tint: Tint.blue),
                title: l.restoreBackup,
                onTap: _restore,
              ),
            ]),
            SectionHeader(l.navExams),
            GroupCard(children: [
              RowTile(
                leading: const TintTile(Icons.update, tint: Tint.indigo),
                title: l.checkExamUpdates,
                subtitle: l.checkExamUpdatesSub,
                onTap: _checkSpecs,
              ),
            ]),
            SectionHeader(l.secPrivacy),
            GroupCard(children: [
              RowTile(
                leading: const TintTile(Icons.delete_forever_outlined, tint: Tint.rose),
                title: l.deleteAllData,
                onTap: _deleteAll,
              ),
            ]),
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
