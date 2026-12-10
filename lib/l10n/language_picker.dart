import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'l10n.dart';

/// Bottom sheet listing the app languages, each written in its own script.
Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(localeProvider)?.languageCode;
  final picked = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: RadioGroup<String>(
        groupValue: current ?? '',
        onChanged: (v) => Navigator.pop(ctx, v),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(ctx.l10n.language, style: Theme.of(ctx).textTheme.titleMedium)),
          RadioListTile<String>(value: '', title: Text(ctx.l10n.phoneLanguage)),
          for (final e in appLanguages.entries)
            RadioListTile<String>(value: e.key, title: Text(e.value)),
        ]),
      ),
    ),
  );
  if (picked == null) return;
  await ref.read(localeProvider.notifier).set(picked.isEmpty ? null : picked);
}

/// Name of the language in use, for a settings row.
String currentLanguageName(BuildContext context, WidgetRef ref) {
  final code = ref.watch(localeProvider)?.languageCode;
  return code == null ? context.l10n.phoneLanguage : appLanguages[code]!;
}
