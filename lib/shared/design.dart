import 'package:flutter/material.dart';

import '../app/theme.dart';

/// The soft tints that tell tools, exam groups and documents apart
/// (design system: "soft-tinted semantic icon tiles").
enum Tint { blue, teal, amber, violet, rose, indigo, green, grey }

extension TintColors on Tint {
  /// (background, icon) for the current brightness.
  (Color, Color) colors(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark) {
      final fg = switch (this) {
        Tint.blue => const Color(0xFFB0C6FF),
        Tint.teal => const Color(0xFF5EEAD4),
        Tint.amber => const Color(0xFFFFB95F),
        Tint.violet => const Color(0xFFC4B5FD),
        Tint.rose => const Color(0xFFFDA4AF),
        Tint.indigo => const Color(0xFFA5B4FC),
        Tint.green => const Color(0xFF86EFAC),
        Tint.grey => const Color(0xFFC5C6D1),
      };
      return (fg.withValues(alpha: 0.16), fg);
    }
    return switch (this) {
      Tint.blue => (AppColors.blueSoft, AppColors.navy),
      Tint.teal => (AppColors.tealSoft, AppColors.onTealSoft),
      Tint.amber => (AppColors.amberSoft, AppColors.onAmberSoft),
      Tint.violet => (AppColors.violetSoft, AppColors.onVioletSoft),
      Tint.rose => (AppColors.roseSoft, AppColors.onRoseSoft),
      Tint.indigo => (AppColors.indigoSoft, AppColors.onIndigoSoft),
      Tint.green => (AppColors.successSoft, AppColors.onSuccessSoft),
      Tint.grey => (const Color(0xFFEFF1F6), AppColors.slate),
    };
  }
}

/// An icon on a soft tinted rounded square: the leading mark of a row or tile.
class TintTile extends StatelessWidget {
  const TintTile(this.icon, {super.key, this.tint = Tint.blue, this.size = 40});
  final IconData icon;
  final Tint tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tint.colors(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Icon(icon, color: fg, size: size * 0.55),
    );
  }
}

/// A round progress ring with a short figure in the middle ("65%", "2/4").
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, required this.label, this.size = 48, this.onNavy = false});
  final double value;
  final String label;
  final double size;

  /// Light track and white figure, for the navy header.
  final bool onNavy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: value.clamp(0, 1).toDouble(),
            strokeWidth: size / 12,
            strokeCap: StrokeCap.round,
            color: AppColors.amber,
            backgroundColor: onNavy ? Colors.white.withValues(alpha: 0.16) : theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(size / 7),
          child: FittedBox(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: onNavy ? Colors.white : theme.colorScheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// The navy band under a tab's app bar, curving onto the page. Use with an
/// app bar whose shape is square, inside [SeamlessTop].
class HeaderBand extends StatelessWidget {
  const HeaderBand({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );
}

/// A short line of white text under a header's title.
class HeaderSubtitle extends StatelessWidget {
  const HeaderSubtitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.82)),
      );
}

/// Whether a navy app bar's [title] (after a [leading] logo this wide),
/// [pill] and pill [buttons] fit at full size, with [iconButtons] round
/// buttons, on this phone: its width, its text size and the language. When
/// they don't, the pill and pill buttons show only their icon (`compact`),
/// so the title isn't cut off.
bool headerFits(
  BuildContext context, {
  required String title,
  double leading = 0,
  String? pill,
  List<String> buttons = const [],
  int iconButtons = 0,
}) {
  final theme = Theme.of(context);
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  double width(String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  // The title's spacing on both sides, and the 8 after the last button.
  var need = 16 * 2 + 8 + leading + width(title, theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge);
  // Gap, padding, icon and its gap: see [HeaderTitle] and [HeaderPill].
  if (pill != null) need += 8 + 16 + 13 + 4 + width(pill, theme.textTheme.labelSmall);
  // Padding, icon, its gap and the margin: see [HeaderPillButton].
  for (final b in buttons) {
    need += 24 + 16 + 8 + 4 + width(b, theme.textTheme.labelMedium);
  }
  // A round button's 48 tap target and its margin: see [HeaderIconButton].
  need += iconButtons * 52;
  return need + 8 <= MediaQuery.sizeOf(context).width;
}

/// A title with a small pill beside it, for a navy app bar.
class HeaderTitle extends StatelessWidget {
  const HeaderTitle(this.title, {super.key, this.pill, this.leading});
  final String title;
  final Widget? pill;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Row(children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        // The pill keeps its size and the title gets the rest: two Flexibles
        // would each be held to half the room and both get cut off. The pill
        // fits by going compact ([headerFits]).
        Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (pill != null) ...[const SizedBox(width: 8), pill!],
      ]);
}

/// A small pill on the navy header, e.g. "On phone".
class HeaderPill extends StatelessWidget {
  const HeaderPill({super.key, required this.icon, required this.label, this.compact = false});
  final IconData icon;
  final String label;

  /// Only the icon, when the header is short of room ([headerFits]).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Tooltip(
        message: label,
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(color: AppColors.navyCard, shape: BoxShape.circle),
          child: Icon(icon, size: 13, color: AppColors.amber, semanticLabel: label),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: AppColors.amber),
        const SizedBox(width: 4),
        Text(
          label,
          maxLines: 1,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
        ),
      ]),
    );
  }
}

/// A round button on the navy header.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton(
      {super.key, required this.icon, required this.tooltip, required this.onPressed, this.amber = false});
  final Widget icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Amber for the header's main action (e.g. "Add").
  final bool amber;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 4),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: icon,
          iconSize: 20,
          style: IconButton.styleFrom(
            backgroundColor: amber ? AppColors.amber : AppColors.navyCard,
            foregroundColor: amber ? const Color(0xFF0B1C30) : Colors.white,
            minimumSize: const Size(40, 40),
            fixedSize: const Size(40, 40),
          ),
        ),
      );
}

/// A pill-shaped button with a label on the navy header, e.g. "My files".
class HeaderPillButton extends StatelessWidget {
  const HeaderPillButton(
      {super.key, required this.icon, required this.label, required this.onPressed, this.amber = false, this.compact = false});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Only the icon, like [HeaderIconButton], when the header is short of
  /// room ([headerFits]).
  final bool compact;

  /// Amber for the header's main action (e.g. "Add").
  final bool amber;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return HeaderIconButton(tooltip: label, onPressed: onPressed, icon: Icon(icon), amber: amber);
    }
    return Padding(
        padding: const EdgeInsets.only(right: 4),
        child: TextButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 16),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          style: TextButton.styleFrom(
            backgroundColor: amber ? AppColors.amber : AppColors.navyCard,
            foregroundColor: amber ? const Color(0xFF0B1C30) : Colors.white,
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: const StadiumBorder(),
            textStyle: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      );
  }
}

/// A readiness card on the navy header: ring, title and caption.
class HeaderStat extends StatelessWidget {
  const HeaderStat({
    super.key,
    required this.label,
    required this.ring,
    required this.ringLabel,
    required this.value,
    required this.caption,
    this.onTap,
    this.captionAmber = false,
  });
  final String label;
  final double ring;
  final String ringLabel;
  final String value;
  final String caption;
  final bool captionAmber;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.navyCard,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.75))),
            const SizedBox(height: 10),
            Row(children: [
              ProgressRing(value: ring, label: ringLabel, size: 44, onNavy: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                  Text(caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: captionAmber ? AppColors.amber : Colors.white.withValues(alpha: 0.75),
                      )),
                ]),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// The warm amber banner for a screen's main action.
class ActionBanner extends StatelessWidget {
  const ActionBanner({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const ink = Color(0xFF0B1C30);
    return Card(
      color: AppColors.amber,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Icon(icon, color: AppColors.navy, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: theme.textTheme.titleLarge?.copyWith(color: ink)),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: ink.withValues(alpha: 0.85))),
              ]),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, color: ink),
          ]),
        ),
      ),
    );
  }
}

/// A white card holding rows, with hairlines between them.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        child: Column(children: [
          for (final (i, c) in children.indexed) ...[if (i > 0) const Divider(indent: 16, endIndent: 16), c],
        ]),
      );
}

/// One row of a [GroupCard]: a leading mark, title, subtitle and an end.
class RowTile extends StatelessWidget {
  const RowTile({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.extra,
    this.trailing,
    this.onTap,
  });
  final Widget leading;
  final String title;
  final String? subtitle;

  /// A further line under the subtitle, e.g. a coloured call to action.
  final Widget? extra;

  /// Defaults to a chevron when [onTap] is set.
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: theme.textTheme.bodySmall),
              ],
              if (extra != null) ...[const SizedBox(height: 2), extra!],
            ]),
          ),
          const SizedBox(width: 8),
          trailing ?? (onTap != null ? Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant) : const SizedBox()),
        ]),
      ),
    );
  }
}

/// A small status pill: "Ready", "7 days left", "6 saved".
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.tint = Tint.green});
  final String label;
  final Tint tint;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tint.colors(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// A compact outlined pill button, e.g. "Add" at the end of a row.
class SmallPillButton extends StatelessWidget {
  const SmallPillButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: EdgeInsets.symmetric(horizontal: icon == null ? 14 : 12),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.compact,
      textStyle: Theme.of(context).textTheme.labelMedium,
    );
    if (icon == null) return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

/// A search field for the navy header.
class HeaderSearch extends StatelessWidget {
  const HeaderSearch({super.key, required this.hint, required this.onChanged, this.controller});
  final String hint;
  final ValueChanged<String> onChanged;

  /// Lets the screen clear the text (e.g. "Clear filters").
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soft = Colors.white.withValues(alpha: 0.7);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white),
      cursorColor: AppColors.amber,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: theme.textTheme.bodyLarge?.copyWith(color: soft),
        prefixIcon: Icon(Icons.search, color: soft),
        filled: true,
        fillColor: AppColors.navyCard,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
        enabledBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.amber, width: 1.5),
        ),
      ),
    );
  }
}

/// A screen title with a short line under it, for a navy app bar.
class TitleWithSubtitle extends StatelessWidget {
  const TitleWithSubtitle(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.78)),
      ),
    ]);
  }
}

/// The white bar at the bottom of a screen that holds its main action.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerLow : Colors.white,
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), child: child),
      ),
    );
  }
}

/// The tall navy header of a full-screen step (welcome, backup): a mark,
/// a big title and a line under it. Paints behind the status bar.
class HeroHeader extends StatelessWidget {
  const HeroHeader({super.key, required this.mark, required this.title, required this.subtitle});
  final Widget mark;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 28, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl)),
      ),
      child: Column(children: [
        mark,
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: theme.textTheme.displaySmall?.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.82))),
      ]),
    );
  }
}

/// A soft tinted box with an icon: reassurance (green), warning (amber).
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.icon, required this.text, this.title, this.tint = Tint.amber});
  final IconData icon;
  final String? title;
  final String text;
  final Tint tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = tint.colors(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, color: fg, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (title != null) Text(title!, style: theme.textTheme.titleSmall?.copyWith(color: fg)),
            Text(text, style: theme.textTheme.bodySmall?.copyWith(color: fg)),
          ]),
        ),
      ]),
    );
  }
}

/// One line of figures on the navy header, e.g. "3 files · 7 pages · 620 KB".
class HeaderSummary extends StatelessWidget {
  const HeaderSummary(this.text, {super.key, this.badge});
  final String text;

  /// A short amber word on the right, e.g. "Ready".
  final String? badge;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Row(children: [
          Expanded(child: Text(text, style: monoText(context, color: Colors.white.withValues(alpha: 0.9)))),
          if (badge != null)
            Text(badge!, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.amber)),
        ]),
      );
}

/// "Page 2 of 5" with previous / next arrows, on the navy header band.
class PageNavBar extends StatelessWidget {
  const PageNavBar({super.key, required this.label, this.onPrev, this.onNext});
  final String label;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, VoidCallback? onTap) => IconButton(
          onPressed: onTap,
          icon: Icon(icon),
          color: Colors.white,
          disabledColor: Colors.white24,
          style: IconButton.styleFrom(backgroundColor: AppColors.navyCard),
        );
    return Row(children: [
      arrow(Icons.chevron_left, onPrev),
      Expanded(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: monoText(context, color: Colors.white, size: 14),
        ),
      ),
      arrow(Icons.chevron_right, onNext),
    ]);
  }
}
