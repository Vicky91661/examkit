import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';
import '../../autofill/data/portals.dart';
import '../../autofill/presentation/portal_list_screen.dart';
import '../../feed/data/feed_repository.dart';
import '../../feed/presentation/notices_screen.dart';
import '../../tracker/data/tracker_repository.dart';
import '../../tracker/presentation/applications_screen.dart';
import '../../../l10n/labels.dart';
import '../../../shared/widgets.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/data/profile_schema.dart';
import '../../vault/data/vault_repository.dart';
import '../data/exam_repository.dart';
import '../../../app/theme.dart';

/// Spec card for one exam: what to upload, the copy panel for form fields,
/// and the button that generates the kit.
class ExamDetailScreen extends ConsumerWidget {
  const ExamDetailScreen({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exam = ref.watch(examByIdProvider(examId));
    final vault = ref.watch(vaultProvider).value ?? {};
    final profile = ref.watch(profileProvider).value ?? {};
    final theme = Theme.of(context);
    final l = context.l10n;
    ref.watch(feedProvider); // the tracking year follows the notices

    return exam.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (e) {
        if (e == null) {
          return Scaffold(body: Center(child: Text(l.examNotFound)));
        }
        return Scaffold(
          appBar: AppBar(title: Text(e.name)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!e.verified || e.notes.isNotEmpty)
                Card(
                  color: e.verified ? null : theme.colorScheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!e.verified) Text(l.checkNotification, style: theme.textTheme.titleSmall),
                        for (final n in e.notes) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $n')),
                      ],
                    ),
                  ),
                ),
              if (e.ageRule != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: Text(l.toolAge),
                    subtitle: Text(l.toolAgeSub),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/exams/$examId/age'),
                  ),
                ),
              const SizedBox(height: 8),
              Text(l.filesToUpload, style: theme.textTheme.titleMedium),
              if (e.uploads.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.noUploadsToMake)),
              for (final u in e.uploads)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    vault.has(u.from) ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: vault.has(u.from) ? AppColors.success : null,
                  ),
                  title: Text(u.label),
                  subtitle: Text(
                    '${u.spec.describe}${vault.has(u.from) ? '' : '\n${l.addDocInVault(l.docLabel(u.from))}'}',
                  ),
                ),
              const SizedBox(height: 8),
              if (e.uploads.isNotEmpty)
                BusyButton(
                  label: l.generateKit,
                  icon: Icons.auto_fix_high,
                  onPressed: () => context.go('/exams/$examId/kit'),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => trackExam(context, ref, examId: examId, examName: e.name),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                    (ref.watch(trackerProvider).value ?? const []).any(
                          (a) => a.examId == examId && a.year == trackingYear(ref, examId),
                        )
                        ? l.openMyApplication
                        : l.trackThisApplication,
                  ),
                ),
              ),
              if (ref.watch(portalCatalogProvider).value?.forExam(examId) case final portal?) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.tonalIcon(
                    onPressed: () => context.push(browseLocation(portal.url, portal.name, examId: examId)),
                    icon: const Icon(Icons.edit_note),
                    label: Text(l.fillInExamKit),
                  ),
                ),
              ],
              if (e.sourceUrl != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse(e.sourceUrl!), mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(l.openOfficialSite),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ExamNoticesSection(examId: examId),
              const SizedBox(height: 24),
              Text(l.formFieldsTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l.formFieldsHelp, style: theme.textTheme.bodySmall),
              for (final f in e.fields)
                Builder(
                  builder: (context) {
                    final raw = profile[f.profileKey] ?? '';
                    final value = applyTransform(raw, f.transform);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(f.portalLabel, style: theme.textTheme.bodySmall),
                      subtitle: Text(
                        value.isEmpty ? l.notFilled : value,
                        style: value.isEmpty ? TextStyle(color: theme.colorScheme.outline) : theme.textTheme.bodyLarge,
                      ),
                      trailing: value.isEmpty
                          ? TextButton(onPressed: () => context.go('/profile'), child: Text(l.add))
                          : const Icon(Icons.copy, size: 18),
                      onTap: value.isEmpty
                          ? null
                          : () {
                              Clipboard.setData(ClipboardData(text: value));
                              final field = profileFieldByKey(f.profileKey);
                              showSnack(context, l.copiedField(field == null ? f.portalLabel : l.fieldLabel(field)));
                            },
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
