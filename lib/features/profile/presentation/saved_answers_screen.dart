import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets.dart';
import '../../autofill/data/saved_answers.dart';
import '../data/profile_repository.dart';

/// Answers typed on portals for questions the profile doesn't have: view,
/// correct or delete them.
class SavedAnswersScreen extends ConsumerWidget {
  const SavedAnswersScreen({super.key});

  Future<void> _write(WidgetRef ref, Map<String, String> Function(Map<String, String>) change) async {
    final profile = await ref.read(profileProvider.future);
    await ref.read(profileProvider.notifier).saveAll(change({...profile}));
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, SavedAnswer a) async {
    final l = context.l10n;
    final v = (await askText(context, title: l.editAnswer, okLabel: l.save, initial: a.value, label: a.label, multiline: true))
        ?.trim();
    if (v == null) return;
    await _write(ref, (p) {
      if (v.isEmpty) {
        p.remove(a.storageKey);
      } else {
        p[a.storageKey] = a.withValue(v, DateTime.now()).encode();
      }
      return p;
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final answers = savedAnswers(ref.watch(profileProvider).value ?? const {}).values.toList()
      ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return Scaffold(
      appBar: AppBar(
        title: Text(l.savedAnswersTitle),
        actions: [
          if (answers.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (_) async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l.savedAnswersDeleteAll),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
                    ],
                  ),
                );
                if (ok == true) await _write(ref, (p) => p..removeWhere((k, _) => k.startsWith(answerPrefix)));
              },
              itemBuilder: (_) => [PopupMenuItem(value: 'all', child: Text(l.savedAnswersDeleteAll))],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(answers.isEmpty ? l.savedAnswersEmpty : l.savedAnswersHelp, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          for (final a in answers)
            Card(
              child: ListTile(
                title: Text(a.label, style: theme.textTheme.bodySmall),
                subtitle: Text(a.value, style: theme.textTheme.bodyLarge),
                onTap: () => _edit(context, ref, a),
                trailing: IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _write(ref, (p) => p..remove(a.storageKey)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
