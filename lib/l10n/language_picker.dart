import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/theme.dart';
import '../shared/design.dart';
import 'l10n.dart';

/// Each language's name in English, under its own script on the picker.
const _englishNames = {
  'en': 'English',
  'hi': 'Hindi',
  'mr': 'Marathi',
  'bn': 'Bengali',
  'ta': 'Tamil',
  'te': 'Telugu',
};

/// Bottom sheet with the app languages as cards, each written in its own
/// script. Picking one applies it at once.
Future<void> showLanguagePicker(BuildContext context, WidgetRef ref) async {
  final current = ref.read(localeProvider)?.languageCode ?? '';
  final picked = await showModalBottomSheet<String>(
    useRootNavigator: true,
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      final l = ctx.l10n;
      final theme = Theme.of(ctx);
      Widget card(String code, String name, String sub) => _LanguageCard(
            name: name,
            sub: sub,
            selected: current == code,
            onTap: () => Navigator.pop(ctx, code),
          );
      final codes = appLanguages.keys.toList();
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.language, style: theme.textTheme.headlineSmall),
            Text(l.languageSheetSub, style: theme.textTheme.bodySmall),
            const SizedBox(height: 14),
            card('', l.phoneLanguage, ''),
            const SizedBox(height: 10),
            for (var i = 0; i < codes.length; i += 2) ...[
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: card(codes[i], appLanguages[codes[i]]!, _englishNames[codes[i]]!)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < codes.length
                        ? card(codes[i + 1], appLanguages[codes[i + 1]]!, _englishNames[codes[i + 1]]!)
                        : const SizedBox(),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
            ],
            _Note(l.languageNote),
          ]),
        ),
      );
    },
  );
  if (picked == null) return;
  await ref.read(localeProvider.notifier).set(picked.isEmpty ? null : picked);
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.name, required this.sub, required this.selected, required this.onTap});
  final String name;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = theme.brightness == Brightness.dark ? scheme.primary : AppColors.navy;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.surfaceContainerLow : theme.cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: selected ? accent : scheme.outlineVariant, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: theme.textTheme.titleLarge),
                  if (sub.isNotEmpty) Text(sub, style: theme.textTheme.bodySmall),
                ]),
              ),
              if (selected) Icon(Icons.check_circle, color: accent, size: 22),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A soft amber note.
class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = Tint.amber.colors(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, size: 18, color: fg),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: fg))),
      ]),
    );
  }
}

/// Name of the language in use, for a settings row.
String currentLanguageName(BuildContext context, WidgetRef ref) {
  final code = ref.watch(localeProvider)?.languageCode;
  return code == null ? context.l10n.phoneLanguage : appLanguages[code]!;
}
