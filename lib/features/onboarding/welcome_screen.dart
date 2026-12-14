import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../shared/design.dart';
import '../../shared/widgets.dart';
import '../account/data/account_service.dart';
import '../account/presentation/account_screen.dart';
import '../goals/data/goals.dart';
import '../share_in/share_in_listener.dart';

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
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          HeroHeader(
            mark: const BrandLogo(size: 72),
            title: l.welcomeTitle,
            subtitle: l.welcomeSubtitle,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Card(
                child: Padding(padding: EdgeInsets.all(16), child: LoginForm(showIntro: false)),
              ),
              const SizedBox(height: 10),
              NoteBox(icon: Icons.shield_outlined, title: l.onPhoneTitle, text: l.onPhoneBody, tint: Tint.green),
              const SizedBox(height: 10),
              GroupCard(children: [
                RowTile(
                  leading: const TintTile(Icons.cloud_done_outlined),
                  title: l.featBackupTitle,
                  subtitle: l.featBackupSub,
                ),
                RowTile(
                  leading: const TintTile(Icons.auto_fix_high, tint: Tint.teal),
                  title: l.featToolsTitle,
                  subtitle: l.featToolsSub,
                ),
                RowTile(
                  leading: const TintTile(Icons.notifications_active_outlined, tint: Tint.violet),
                  title: l.featRemindersTitle,
                  subtitle: l.featRemindersSub,
                ),
              ]),
              const SizedBox(height: 10),
              NoteBox(icon: Icons.info_outline, text: l.welcomeSkipWarning),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => context.pop(), child: Text(l.welcomeSkip)),
            ]),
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
    // Opened to work on a shared file: ask next time instead.
    if (await ShareInListener.launchedWithFiles || !mounted) return;
    if (user == null) {
      await context.push('/welcome');
    } else if (goals == null) {
      await context.push('/goals?after=login');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
