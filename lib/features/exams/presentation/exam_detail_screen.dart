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
import '../../../shared/design.dart';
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
        final ready = e.uploads.where((u) => vault.has(u.from)).length;
        final tracked = (ref.watch(trackerProvider).value ?? const []).any(
          (a) => a.examId == examId && a.year == trackingYear(ref, examId),
        );
        final host = e.sourceUrl == null ? '' : (Uri.tryParse(e.sourceUrl!)?.host ?? '').replaceFirst('www.', '');
        return Scaffold(
          appBar: AppBar(title: TitleWithSubtitle(e.name, [e.body, if (host.isNotEmpty) host].join(' · '))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (!e.verified || e.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                NoteBox(
                  icon: Icons.info_outline,
                  title: e.verified ? null : l.checkNotification,
                  text: e.notes.map((n) => '• $n').join('\n'),
                  tint: e.verified ? Tint.blue : Tint.amber,
                ),
              ],
              SectionHeader(
                l.filesToUpload,
                trailing: e.uploads.isEmpty
                    ? null
                    : Text(l.vaultReadyOf(ready, e.uploads.length), style: theme.textTheme.labelMedium),
              ),
              if (e.uploads.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l.noUploadsToMake))
              else
                GroupCard(children: [
                  for (final u in e.uploads)
                    RowTile(
                      leading: TintTile(
                        vault.has(u.from) ? Icons.check : Icons.upload_file_outlined,
                        tint: vault.has(u.from) ? Tint.green : Tint.grey,
                      ),
                      title: u.label,
                      extra: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(u.spec.describe, style: monoText(context)),
                        if (!vault.has(u.from))
                          Text(l.addDocInVault(l.docLabel(u.from)), style: theme.textTheme.bodySmall),
                      ]),
                      trailing: vault.has(u.from)
                          ? StatusChip(l.statReady)
                          : SmallPillButton(label: l.add, onPressed: () => context.go('/vault')),
                    ),
                ]),
              const SizedBox(height: 14),
              if (e.uploads.isNotEmpty) ...[
                BusyButton(
                  label: l.generateKit,
                  icon: Icons.auto_fix_high,
                  onPressed: () => context.go('/exams/$examId/kit'),
                ),
                const SizedBox(height: 8),
              ],
              if (ref.watch(portalCatalogProvider).value?.forExam(examId) case final portal?) ...[
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push(browseLocation(portal.url, portal.name, examId: examId)),
                    icon: const Icon(Icons.edit_note),
                    label: Text(l.fillInExamKit),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => trackExam(context, ref, examId: examId, examName: e.name),
                    icon: const Icon(Icons.fact_check_outlined, size: 18),
                    label: Text(tracked ? l.openMyApplication : l.trackThisApplication, textAlign: TextAlign.center),
                  ),
                ),
                if (e.sourceUrl != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse(e.sourceUrl!), mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: Text(l.openOfficialSite, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ]),
              if (e.ageRule != null) ...[
                const SizedBox(height: 10),
                Card(
                  child: RowTile(
                    leading: const TintTile(Icons.cake_outlined, tint: Tint.teal),
                    title: l.toolAge,
                    subtitle: l.toolAgeSub,
                    onTap: () => context.go('/exams/$examId/age'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ExamNoticesSection(examId: examId),
              SectionHeader(l.formFieldsTitle),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(l.formFieldsHelp, style: theme.textTheme.bodySmall),
              ),
              if (e.fields.isNotEmpty)
                GroupCard(children: [
              for (final f in e.fields)
                Builder(
                  builder: (context) {
                    final raw = profile[f.profileKey] ?? '';
                    final value = applyTransform(raw, f.transform);
                    return ListTile(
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
                ]),
            ],
          ),
        );
      },
    );
  }
}
