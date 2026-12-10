import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'crypto_box.dart';

import '../../l10n/l10n.dart';

class LockState {
  const LockState({
    this.ready = false,
    this.enabled = false,
    this.biometric = false,
    this.locked = false,
  });
  final bool ready;
  final bool enabled;
  final bool biometric;
  final bool locked;

  LockState copyWith({bool? enabled, bool? biometric, bool? locked}) => LockState(
        ready: true,
        enabled: enabled ?? this.enabled,
        biometric: biometric ?? this.biometric,
        locked: locked ?? this.locked,
      );
}

/// PIN + fingerprint app lock. Locks at start and after [relockAfter] in the
/// background. While enabled, screenshots and the recents preview are blocked
/// (Android FLAG_SECURE).
class AppLockController extends Notifier<LockState> {
  static const relockAfter = Duration(minutes: 2);
  static const _window = MethodChannel('examkit/window');
  static const _pinHash = 'examkit.pinHash';
  static const _pinSalt = 'examkit.pinSalt';
  DateTime? _pausedAt;

  @override
  LockState build() {
    _load();
    return const LockState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('lockEnabled') ?? false;
    state = LockState(
      ready: true,
      enabled: enabled,
      biometric: prefs.getBool('lockBiometric') ?? false,
      locked: enabled,
    );
    await _setSecure(enabled);
  }

  Future<void> _setSecure(bool secure) async {
    try {
      await _window.invokeMethod('setSecure', {'secure': secure});
    } on MissingPluginException {
      // iOS / tests: no FLAG_SECURE equivalent.
    }
  }

  void onPaused() => _pausedAt = DateTime.now();

  void onResumed() {
    final at = _pausedAt;
    _pausedAt = null;
    if (state.enabled && at != null && DateTime.now().difference(at) > relockAfter) {
      state = state.copyWith(locked: true);
    }
  }

  Future<bool> verifyPin(String pin) async {
    final storage = KeyManager.storage;
    final salt = await storage.read(key: _pinSalt);
    final hash = await storage.read(key: _pinHash);
    if (salt == null || hash == null) return false;
    return await CryptoBox.hashPin(pin, base64Decode(salt)) == hash;
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await verifyPin(pin);
    if (ok) state = state.copyWith(locked: false);
    return ok;
  }

  Future<bool> unlockWithBiometric({String reason = 'Unlock ExamKit'}) async {
    try {
      final ok = await LocalAuthentication().authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      if (ok) state = state.copyWith(locked: false);
      return ok;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  static Future<bool> biometricAvailable() async {
    try {
      final auth = LocalAuthentication();
      return await auth.isDeviceSupported() && await auth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  Future<void> enable(String pin) async {
    final salt = CryptoBox.randomBytes(16);
    await KeyManager.storage.write(key: _pinSalt, value: base64Encode(salt));
    await KeyManager.storage.write(key: _pinHash, value: await CryptoBox.hashPin(pin, salt));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lockEnabled', true);
    state = state.copyWith(enabled: true, locked: false);
    await _setSecure(true);
  }

  Future<void> disable() async {
    await KeyManager.storage.delete(key: _pinSalt);
    await KeyManager.storage.delete(key: _pinHash);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lockEnabled', false);
    await prefs.setBool('lockBiometric', false);
    state = state.copyWith(enabled: false, biometric: false, locked: false);
    await _setSecure(false);
  }

  Future<void> setBiometric(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('lockBiometric', on);
    state = state.copyWith(biometric: on);
  }
}

final appLockProvider = NotifierProvider<AppLockController, LockState>(AppLockController.new);

/// Wraps the whole app; covers it with the lock screen while locked.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final c = ref.read(appLockProvider.notifier);
    if (s == AppLifecycleState.paused) c.onPaused();
    if (s == AppLifecycleState.resumed) c.onResumed();
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    if (!lock.ready) return ColoredBox(color: Theme.of(context).colorScheme.surface);
    return Stack(children: [
      widget.child,
      if (lock.locked) const Positioned.fill(child: _LockScreen()),
    ]);
  }
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen();

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  String? _error;
  int _wrong = 0;
  DateTime? _waitUntil;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(appLockProvider).biometric) {
        ref.read(appLockProvider.notifier).unlockWithBiometric(reason: context.l10n.unlockApp);
      }
    });
  }

  Future<bool> _submit(String pin) async {
    final wait = _waitUntil;
    if (wait != null && DateTime.now().isBefore(wait)) {
      setState(() => _error = context.l10n.tooManyTries(wait.difference(DateTime.now()).inSeconds + 1));
      return false;
    }
    final ok = await ref.read(appLockProvider.notifier).unlockWithPin(pin);
    if (!ok) {
      _wrong++;
      setState(() {
        _error = context.l10n.wrongPin;
        if (_wrong % 5 == 0) {
          _waitUntil = DateTime.now().add(const Duration(seconds: 30));
          _error = context.l10n.tooManyTries(30);
        }
      });
    }
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: PinPad(
            title: context.l10n.enterPin,
            error: _error,
            onComplete: _submit,
            onBiometric: lock.biometric
                ? () => ref.read(appLockProvider.notifier).unlockWithBiometric(reason: context.l10n.unlockApp)
                : null,
          ),
        ),
      ),
    );
  }
}

/// 4-digit PIN pad. [onComplete] returns false to clear and retry.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.title, required this.onComplete, this.error, this.onBiometric});
  final String title;
  final String? error;
  final Future<bool> Function(String pin) onComplete;
  final VoidCallback? onBiometric;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _busy = false;

  Future<void> _tap(String d) async {
    if (_busy || _pin.length >= 4) return;
    setState(() => _pin += d);
    if (_pin.length == 4) {
      _busy = true;
      final ok = await widget.onComplete(_pin);
      if (!mounted) return;
      _busy = false;
      if (!ok) setState(() => _pin = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget key(String d) => SizedBox(
          width: 76,
          height: 64,
          child: TextButton(
            onPressed: () => _tap(d),
            child: Text(d, style: theme.textTheme.headlineSmall),
          ),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.lock_outline, size: 40, color: theme.colorScheme.primary),
      const SizedBox(height: 12),
      Text(widget.title, style: theme.textTheme.titleMedium),
      const SizedBox(height: 16),
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 4; i++)
          Container(
            margin: const EdgeInsets.all(8),
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _pin.length ? theme.colorScheme.primary : null,
              border: Border.all(color: theme.colorScheme.primary, width: 2),
            ),
          ),
      ]),
      SizedBox(
        height: 24,
        child: widget.error == null
            ? null
            : Text(widget.error!, style: TextStyle(color: theme.colorScheme.error)),
      ),
      for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9']])
        Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) key(d)]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 76,
          height: 64,
          child: widget.onBiometric == null
              ? null
              : IconButton(onPressed: widget.onBiometric, icon: const Icon(Icons.fingerprint, size: 32)),
        ),
        key('0'),
        SizedBox(
          width: 76,
          height: 64,
          child: IconButton(
            onPressed: _pin.isEmpty ? null : () => setState(() => _pin = _pin.substring(0, _pin.length - 1)),
            icon: const Icon(Icons.backspace_outlined),
          ),
        ),
      ]),
    ]);
  }
}
