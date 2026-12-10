import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../settings/presentation/passphrase_dialog.dart';
import '../data/account_service.dart';
import '../data/cloud_backup.dart';

/// Optional phone + OTP account and encrypted cloud backup.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ready = ref.watch(firebaseReadyProvider);
    final user = ref.watch(authUserProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: !ready
          ? EmptyHint(icon: Icons.cloud_off_outlined, text: l.accountsOff)
          : user.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.somethingWrong)),
              data: (u) => u == null ? const _PhoneLogin() : _SignedIn(user: u),
            ),
    );
  }
}

String _when(BuildContext context, DateTime t) =>
    DateFormat('d MMM yyyy, h:mm a', Localizations.localeOf(context).languageCode).format(t.toLocal());

/// Phone number, then the OTP.
class _PhoneLogin extends ConsumerStatefulWidget {
  const _PhoneLogin();

  @override
  ConsumerState<_PhoneLogin> createState() => _PhoneLoginState();
}

class _PhoneLoginState extends ConsumerState<_PhoneLogin> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  OtpSent? _sent;
  bool _busy = false;
  String? _error;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _wait = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _wait--);
      if (_wait <= 0) t.cancel();
    });
  }

  Future<void> _send({bool resend = false}) async {
    final phone = indianMobile(_phone.text);
    if (phone == null) {
      setState(() => _error = context.l10n.invalidMobile);
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final sent = await ref
          .read(phoneLoginProvider)
          .sendCode(phone, resendToken: resend ? _sent?.resendToken : null);
      if (!mounted) return;
      // null: Android read the SMS itself and the user is signed in.
      if (sent != null) {
        setState(() => _sent = sent);
        _startTimer();
      }
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final sent = _sent;
    if (sent == null || _code.text.length != 6) return;
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(phoneLoginProvider).verify(sent, _code.text);
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final sent = _sent;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.signInTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(l.signInWhy),
      const SizedBox(height: 20),
      if (sent == null) ...[
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          decoration: InputDecoration(
            labelText: l.fMobile,
            prefixText: '+91 ',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _send(),
        ),
        const SizedBox(height: 16),
        BusyButton(label: l.sendOtp, busy: _busy, onPressed: _send, icon: Icons.sms_outlined),
      ] else ...[
        Text(l.otpSentTo(sent.phone)),
        const SizedBox(height: 12),
        TextField(
          controller: _code,
          autofocus: true,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          decoration: InputDecoration(labelText: l.otp, border: const OutlineInputBorder()),
          onChanged: (v) {
            if (v.length == 6) _verify();
          },
        ),
        const SizedBox(height: 16),
        BusyButton(label: l.verify, busy: _busy, onPressed: _verify, icon: Icons.verified_outlined),
        const SizedBox(height: 8),
        Row(children: [
          TextButton(
            onPressed: _busy ? null : () => setState(() { _sent = null; _code.clear(); _error = null; }),
            child: Text(l.changeNumber),
          ),
          const Spacer(),
          TextButton(
            onPressed: _busy || _wait > 0 ? null : () => _send(resend: true),
            child: Text(_wait > 0 ? l.resendIn(_wait) : l.resendOtp),
          ),
        ]),
      ],
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ),
    ]);
  }
}

class _SignedIn extends ConsumerStatefulWidget {
  const _SignedIn({required this.user});
  final User user;

  @override
  ConsumerState<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends ConsumerState<_SignedIn> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerRestore());
  }

  CloudBackupController get _cloud => ref.read(cloudBackupProvider.notifier);

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Right after signing in on a phone that is not backing up yet: if the
  /// account already has a cloud copy, offer to bring it back.
  Future<void> _offerRestore() async {
    if (ref.read(cloudBackupProvider).enabled) return;
    DateTime? remote;
    try {
      remote = await _cloud.remoteBackupAt();
    } catch (_) {
      return;
    }
    if (remote == null || !mounted) return;
    await _restoreFlow(remote);
  }

  /// Returns false if the student chose not to restore.
  Future<bool> _restoreFlow(DateTime remote) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.cloud_download_outlined),
        title: Text(l.cloudFoundTitle),
        content: Text(l.cloudFoundBody(_when(ctx, remote))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.notNow)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.restore)),
        ],
      ),
    );
    if (yes != true || !mounted) return false;
    final pass = await askPassphrase(context, confirm: false);
    if (pass == null || !mounted) return false;
    await _run(() async {
      await _cloud.restore(pass);
      if (mounted) showSnack(context, context.l10n.restored);
    });
    return true;
  }

  Future<void> _turnOn() async {
    final l = context.l10n;
    DateTime? remote;
    setState(() => _busy = true);
    try {
      remote = await _cloud.remoteBackupAt();
    } catch (e) {
      if (mounted) showSnack(context, l.error(e));
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    // Never overwrite an existing cloud copy without offering it first.
    if (remote != null) {
      await _restoreFlow(remote);
      return;
    }
    final pass = await askPassphrase(context, confirm: true);
    if (pass == null) return;
    await _run(() async {
      await _cloud.enable(pass);
      if (!mounted) return;
      final s = ref.read(cloudBackupProvider);
      showSnack(context, s.lastBackupAt == null ? l.nothingToBackUp : l.backedUp);
    });
  }

  Future<bool> _confirm(String title, String body, String action, {bool danger = false}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.l10n.cancel)),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cloud = ref.watch(cloudBackupProvider);
    final busy = _busy || cloud.busy;
    final phone = widget.user.phoneNumber ?? '';
    return AbsorbPointer(
      absorbing: busy,
      child: ListView(children: [
        if (busy) const LinearProgressIndicator(),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.phone_android)),
          title: Text(l.signedInAs(phone)),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(l.cloudBackup, style: theme.textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l.cloudBackupExplain, style: theme.textTheme.bodySmall),
        ),
        if (!cloud.enabled)
          Padding(
            padding: const EdgeInsets.all(16),
            child: BusyButton(label: l.turnOnCloudBackup, busy: busy, onPressed: _turnOn, icon: Icons.cloud_upload_outlined),
          )
        else ...[
          ListTile(
            leading: Icon(Icons.cloud_done_outlined, color: Colors.green.shade700),
            title: Text(cloud.lastBackupAt == null ? l.notBackedUpYet : l.lastBackup(_when(context, cloud.lastBackupAt!))),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BusyButton(
              label: l.backUpNow,
              busy: busy,
              icon: Icons.backup_outlined,
              onPressed: () => _run(() async {
                final done = await _cloud.backupNow();
                if (mounted) showSnack(this.context, done ? l.backedUp : l.nothingToBackUp);
              }),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download_outlined),
            title: Text(l.restoreFromCloud),
            onTap: () => _run(() async {
              final remote = await _cloud.remoteBackupAt();
              if (!mounted) return;
              if (remote == null) {
                showSnack(this.context, l.cloudNotFound);
              } else {
                unawaited(_restoreFlow(remote));
              }
            }),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(l.stopCloudBackup),
            onTap: () => _run(_cloud.disable),
          ),
        ],
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: Text(l.deleteCloudCopy),
          onTap: () async {
            if (!await _confirm(l.deleteCloudCopy, l.deleteCloudCopyBody, l.delete)) return;
            await _run(() async {
              await _cloud.deleteCloudCopy();
              if (mounted) showSnack(this.context, l.cloudCopyDeleted);
            });
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(l.signOut),
          onTap: () async {
            if (await _confirm(l.signOut, l.signOutBody, l.signOut)) await _run(_cloud.signOut);
          },
        ),
        ListTile(
          leading: Icon(Icons.person_remove_outlined, color: theme.colorScheme.error),
          title: Text(l.deleteAccount, style: TextStyle(color: theme.colorScheme.error)),
          onTap: () async {
            if (!await _confirm(l.deleteAccount, l.deleteAccountBody, l.delete, danger: true)) return;
            await _run(() async {
              await _cloud.deleteAccount();
              if (mounted) showSnack(this.context, l.accountDeleted);
            });
          },
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}
