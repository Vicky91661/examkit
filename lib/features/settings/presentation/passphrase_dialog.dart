import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

/// Asks for the backup passphrase. With [confirm], asks twice and requires
/// at least 8 characters (used when creating a backup).
Future<String?> askPassphrase(BuildContext context, {required bool confirm}) async {
  final a = TextEditingController(), b = TextEditingController();
  final l = context.l10n;
  String? error;
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(confirm ? l.setBackupPassphrase : l.backupPassphrase),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (confirm) Text(l.passphraseWarning),
            const SizedBox(height: 12),
            TextField(
              controller: a,
              obscureText: true,
              decoration: InputDecoration(labelText: l.passphrase, border: const OutlineInputBorder()),
            ),
            if (confirm) ...[
              const SizedBox(height: 12),
              TextField(
                controller: b,
                obscureText: true,
                decoration: InputDecoration(labelText: l.repeatPassphrase, border: const OutlineInputBorder()),
              ),
            ],
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              if (confirm && a.text.length < 8) {
                setD(() => error = l.useAtLeast8);
              } else if (confirm && a.text != b.text) {
                setD(() => error = l.passphrasesDontMatch);
              } else {
                Navigator.pop(ctx, a.text);
              }
            },
            child: Text(l.continueLabel),
          ),
        ],
      ),
    ),
  );
  a.dispose();
  b.dispose();
  return result;
}
