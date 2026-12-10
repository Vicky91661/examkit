import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../autofill/data/saved_answers.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../account/data/account_service.dart';
import '../../account/data/cloud_backup.dart';
import '../data/profile_repository.dart';
import '../data/profile_schema.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.myProfile), actions: [
        IconButton(
          tooltip: l.settings,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.go('/profile/settings'),
        ),
      ]),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (values) {
          final pct = profileCompleteness(values);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.percentComplete((pct * 100).round()),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: pct, minHeight: 8,
                  borderRadius: BorderRadius.circular(4)),
              const SizedBox(height: 8),
              Text(l.profileIntro),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.document_scanner_outlined),
                  title: Text(l.ocrProfileCard),
                  subtitle: Text(l.ocrProfileCardSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/ocr'),
                ),
              ),
              const SizedBox(height: 4),
              if (ref.watch(firebaseReadyProvider))
                Card(
                  child: ListTile(
                    leading: Icon(ref.watch(cloudBackupProvider).enabled
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined),
                    title: Text(switch (ref.watch(authUserProvider).value) {
                      final u? => l.signedInAs(u.phoneNumber ?? ''),
                      null => l.accountCardSignedOut,
                    }),
                    subtitle: ref.watch(authUserProvider).value == null
                        ? Text(l.accountCardSignedOutSub)
                        : Text(ref.watch(cloudBackupProvider).enabled ? l.cloudBackup : l.turnOnCloudBackup),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/profile/account'),
                  ),
                ),
              for (var i = 0; i < profileSections.length; i++)
                Builder(builder: (context) {
                  final s = profileSections[i];
                  final filled =
                      s.fields.where((f) => values[f.key]?.isNotEmpty ?? false).length;
                  return Card(
                    child: ListTile(
                      title: Text(l.sectionTitle(s)),
                      subtitle: Text(l.filledOf(filled, s.fields.length)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.go('/profile/section/$i'),
                    ),
                  );
                }),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bookmark_outline),
                  title: Text(l.savedAnswersTitle),
                  subtitle: Text(l.savedAnswersSub(savedAnswers(values).length)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/profile/answers'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
