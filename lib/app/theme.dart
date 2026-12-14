import 'package:flutter/material.dart';

/// ExamKit's palette. Navy is the brand; amber marks what needs attention
/// (selection, highlights); blue is for links and secondary actions; slate
/// for quiet text and outlines; greyish white is the page.
abstract final class AppColors {
  static const navy = Color(0xFF001F54);
  static const amber = Color(0xFFFFB703);
  static const blue = Color(0xFF0466C8);
  static const slate = Color(0xFF5C677D);
  static const paper = Color(0xFFF4F6F9);

  static const navyDeep = Color(0xFF00143A);
  static const amberSoft = Color(0xFFFFF1CC);
  static const blueSoft = Color(0xFFE1EEFB);
  static const line = Color(0xFFE2E6EE);

  /// "Done / fits / ready" — kept apart from the brand colours on purpose.
  static const success = Color(0xFF1B7F4B);
  static const successSoft = Color(0xFFE2F3E9);
}

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: AppColors.navy, brightness: b);
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFF9DBBF5),
          onPrimary: AppColors.navyDeep,
          secondary: AppColors.amber,
          onSecondary: AppColors.navyDeep,
          tertiary: const Color(0xFF6EB1F5),
          surface: const Color(0xFF0D1626),
          surfaceContainerLowest: const Color(0xFF0A1220),
          surfaceContainerLow: const Color(0xFF121D31),
          surfaceContainer: const Color(0xFF16233A),
          surfaceContainerHigh: const Color(0xFF1B2A44),
          surfaceContainerHighest: const Color(0xFF22324F),
          outline: const Color(0xFF8C96AB),
          outlineVariant: const Color(0xFF2B3A55),
        )
      : base.copyWith(
          primary: AppColors.navy,
          onPrimary: Colors.white,
          primaryContainer: AppColors.blueSoft,
          onPrimaryContainer: AppColors.navy,
          secondary: AppColors.amber,
          onSecondary: AppColors.navyDeep,
          secondaryContainer: AppColors.amberSoft,
          onSecondaryContainer: const Color(0xFF3D2C00),
          tertiary: AppColors.blue,
          onTertiary: Colors.white,
          tertiaryContainer: AppColors.blueSoft,
          onTertiaryContainer: const Color(0xFF00305F),
          surface: AppColors.paper,
          onSurface: const Color(0xFF111827),
          onSurfaceVariant: AppColors.slate,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: const Color(0xFFF0F2F6),
          surfaceContainerHigh: const Color(0xFFEAEDF2),
          surfaceContainerHighest: const Color(0xFFE3E7EE),
          outline: AppColors.slate,
          outlineVariant: AppColors.line,
        );

  final card = dark ? scheme.surfaceContainerLow : Colors.white;
  final radius = BorderRadius.circular(16);
  final typo = Typography.material2021(platform: TargetPlatform.android);
  // Inter, with the tracking Inter is drawn for: Material's letter spacing
  // is tuned for Roboto and looks loose with it. Weights stay light; only
  // screen titles go to semi-bold.
  final text = (dark ? typo.white : typo.black)
      .apply(fontFamily: 'Inter', bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
  TextStyle? t(TextStyle? s, FontWeight w, double spacing, [Color? color]) =>
      s?.copyWith(fontWeight: w, letterSpacing: spacing, color: color);
  final textTheme = text.copyWith(
    displaySmall: t(text.displaySmall, FontWeight.w600, -0.5),
    headlineMedium: t(text.headlineMedium, FontWeight.w600, -0.4),
    headlineSmall: t(text.headlineSmall, FontWeight.w600, -0.3, scheme.onSurface),
    titleLarge: t(text.titleLarge, FontWeight.w600, -0.2, scheme.onSurface),
    titleMedium: t(text.titleMedium, FontWeight.w500, -0.1, scheme.onSurface),
    titleSmall: t(text.titleSmall, FontWeight.w500, 0, scheme.onSurface),
    bodyLarge: t(text.bodyLarge, FontWeight.w400, 0),
    bodyMedium: t(text.bodyMedium, FontWeight.w400, 0),
    bodySmall: t(text.bodySmall, FontWeight.w400, 0, scheme.onSurfaceVariant),
    labelLarge: t(text.labelLarge, FontWeight.w500, 0),
    labelMedium: t(text.labelMedium, FontWeight.w500, 0),
    labelSmall: t(text.labelSmall, FontWeight.w500, 0.1),
  );

  // Navy bars in light mode carry white text and amber accents.
  final barBg = dark ? scheme.surfaceContainer : AppColors.navy;
  const barFg = Colors.white;

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'Inter',
    textTheme: textTheme,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: barBg,
      foregroundColor: barFg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(color: barFg, fontSize: 20),
      iconTheme: const IconThemeData(color: barFg),
      actionsIconTheme: const IconThemeData(color: barFg),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: barFg,
      unselectedLabelColor: barFg.withValues(alpha: 0.7),
      indicatorColor: AppColors.amber,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      labelStyle: textTheme.labelLarge,
    ),
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: scheme.outlineVariant)),
      clipBehavior: Clip.antiAlias,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: dark ? scheme.primary : AppColors.navy,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: radius),
      subtitleTextStyle: textTheme.bodySmall,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, 48),
        backgroundColor: AppColors.amber,
        foregroundColor: AppColors.navyDeep,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        foregroundColor: dark ? scheme.primary : AppColors.navy,
        side: BorderSide(color: dark ? scheme.outline : AppColors.navy.withValues(alpha: 0.35)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: dark ? scheme.tertiary : AppColors.blue),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.amber,
      foregroundColor: AppColors.navyDeep,
      elevation: 2,
      shape: StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: dark ? scheme.primary : AppColors.blue, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(card),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStateProperty.resolveWith((s) => BorderSide(
            color: s.contains(WidgetState.focused) ? (dark ? scheme.primary : AppColors.blue) : scheme.outlineVariant,
            width: s.contains(WidgetState.focused) ? 2 : 1,
          )),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      constraints: const BoxConstraints(minHeight: 52),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
      hintStyle: WidgetStatePropertyAll(textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      selectedColor: dark ? AppColors.amber.withValues(alpha: 0.25) : AppColors.amberSoft,
      checkmarkColor: dark ? AppColors.amber : AppColors.navy,
      side: BorderSide(color: scheme.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      height: 68,
      indicatorColor: dark ? AppColors.amber.withValues(alpha: 0.25) : AppColors.amberSoft,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? (dark ? AppColors.amber : AppColors.navy) : scheme.outline,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => textTheme.labelMedium?.copyWith(
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
            color: s.contains(WidgetState.selected) ? (dark ? AppColors.amber : AppColors.navy) : scheme.outline,
          )),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: dark ? AppColors.amber : AppColors.blue,
      linearTrackColor: scheme.outlineVariant,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navyDeep,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      actionTextColor: AppColors.amber,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    badgeTheme: const BadgeThemeData(backgroundColor: AppColors.amber, textColor: AppColors.navyDeep),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? (dark ? AppColors.blue : AppColors.navy) : null),
    ),
    bannerTheme: MaterialBannerThemeData(backgroundColor: scheme.secondaryContainer),
  );
}
