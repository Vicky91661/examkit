import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../../shared/widgets.dart';
import '../account/data/account_service.dart';
import '../account/presentation/account_screen.dart';
import '../goals/data/goals.dart';

/// Shown on every app start while the student is not signed in: sign in with
/// Google, or skip after reading what skipping means for their data.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    ref.listen<AsyncValue<User?>>(authUserProvider, (_, next) async {
      if (next.value == null) return;
      // Signed in: backup next (or restoring the account's backup, which
      // brings the goals back too); that screen then asks the goals if
      // they are still unset.
      if (!context.mounted) return;
      context.pushReplacement('/backup-setup');
    });
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 40, 24, 56),
            decoration: BoxDecoration(
              color: dark ? theme.colorScheme.surfaceContainer : AppColors.navy,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(children: [
              const IconBadge(Icons.school, size: 72, color: AppColors.navy, background: AppColors.amber),
              const SizedBox(height: 20),
              Text(
                l.welcomeTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                l.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
              ),
            ]),
          ),
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Card(
                  child: Padding(padding: EdgeInsets.all(16), child: LoginForm(showIntro: false)),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.info_outline, color: theme.colorScheme.onSecondaryContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.welcomeSkipWarning,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => context.pop(), child: Text(l.welcomeSkip)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Once per app start: the sign-in screen when signed out, or the goal
/// question when signed in without goals. Nothing when accounts are off.
class StartupPrompt extends ConsumerStatefulWidget {
  const StartupPrompt({super.key, required this.child});
  final Widget child;

  /// Whether this run of the app has already shown its prompt.
  static bool shown = false;

  @override
  ConsumerState<StartupPrompt> createState() => _StartupPromptState();
}

class _StartupPromptState extends ConsumerState<StartupPrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
  }

  Future<void> _maybePrompt() async {
    if (StartupPrompt.shown || !ref.read(firebaseReadyProvider)) return;
    StartupPrompt.shown = true;
    final User? user;
    try {
      user = await ref.read(authUserProvider.future);
    } catch (_) {
      return;
    }
    final goals = await ref.read(goalsProvider.future);
    if (!mounted) return;
    if (user == null) {
      await context.push('/welcome');
    } else if (goals == null) {
      await context.push('/goals?after=login');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
