import 'package:flutter/material.dart';

/// ExamKit's palette, from the design system (design/stitch/
/// examkit_design_system.md). Deep civic navy is the brand; warm amber marks
/// the main action, the active tab and section markers; ice white is the
/// page and pure white the cards. Blue is for links.
abstract final class AppColors {
  static const navy = Color(0xFF0A2658);
  static const navyDeep = Color(0xFF001236);

  /// A lighter navy for tiles and buttons that sit on a navy header.
  static const navyCard = Color(0xFF152E60);
  static const amber = Color(0xFFFEA619);
  static const blue = Color(0xFF0466C8);
  static const slate = Color(0xFF44464F);
  static const paper = Color(0xFFF8F9FF);

  static const amberSoft = Color(0xFFFEF3C7);
  static const onAmberSoft = Color(0xFF92400E);
  static const blueSoft = Color(0xFFEAF1FF);
  static const line = Color(0xFFC5C6D1);

  /// Soft tints that tell tools, exam groups and file types apart. Each
  /// pairs with the matching `on…` colour for the icon on top of it.
  static const tealSoft = Color(0xFFCCFBF1);
  static const onTealSoft = Color(0xFF115E59);
  static const violetSoft = Color(0xFFEDE9FE);
  static const onVioletSoft = Color(0xFF5B21B6);
  static const roseSoft = Color(0xFFFFE4E6);
  static const onRoseSoft = Color(0xFF9F1239);
  static const indigoSoft = Color(0xFFE0E7FF);
  static const onIndigoSoft = Color(0xFF3730A3);

  /// "Done / fits / ready": kept apart from the brand colours on purpose.
  static const success = Color(0xFF15803D);
  static const successSoft = Color(0xFFDCFCE7);
  static const onSuccessSoft = Color(0xFF14532D);
}

/// The design system's three typefaces.
abstract final class AppFonts {
  /// Headings and big numbers.
  static const heading = 'Mulish';

  /// Body text, labels and buttons.
  static const body = 'InstrumentSans';

  /// Sizes, KB limits and exam codes, e.g. "20–50 KB".
  static const mono = 'SourceCodePro';
}

/// Text in [AppFonts.mono], with digits of equal width so figures line up.
TextStyle monoText(BuildContext context, {Color? color, double size = 12}) => TextStyle(
      fontFamily: AppFonts.mono,
      fontSize: size,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// The shared corner sizes.
abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: AppColors.navy, brightness: b);
  final scheme = dark
      ? base.copyWith(
          primary: const Color(0xFFB0C6FF),
          onPrimary: const Color(0xFF152E60),
          primaryContainer: AppColors.navy,
          onPrimaryContainer: Colors.white,
          secondary: const Color(0xFFFFB95F),
          onSecondary: const Color(0xFF472A00),
          secondaryContainer: const Color(0xFF4A3200),
          onSecondaryContainer: const Color(0xFFFFDDB3),
          tertiary: const Color(0xFF6EB1F5),
          error: const Color(0xFFFFB4AB),
          onError: const Color(0xFF690005),
          errorContainer: const Color(0xFF93000A),
          onErrorContainer: const Color(0xFFFFDAD6),
          surface: const Color(0xFF031427),
          onSurface: const Color(0xFFD3E4FE),
          onSurfaceVariant: const Color(0xFFC5C6D1),
          surfaceContainerLowest: const Color(0xFF000F21),
          surfaceContainerLow: const Color(0xFF0B1C30),
          surfaceContainer: const Color(0xFF102034),
          surfaceContainerHigh: const Color(0xFF1B2B3F),
          surfaceContainerHighest: const Color(0xFF26364A),
          outline: const Color(0xFF8E909A),
          outlineVariant: const Color(0xFF44464F),
        )
      : base.copyWith(
          primary: AppColors.navy,
          onPrimary: Colors.white,
          primaryContainer: AppColors.blueSoft,
          onPrimaryContainer: AppColors.navy,
          secondary: AppColors.amber,
          onSecondary: const Color(0xFF0B1C30),
          secondaryContainer: AppColors.amberSoft,
          onSecondaryContainer: AppColors.onAmberSoft,
          tertiary: AppColors.blue,
          onTertiary: Colors.white,
          tertiaryContainer: AppColors.blueSoft,
          onTertiaryContainer: const Color(0xFF00305F),
          error: const Color(0xFFBA1A1A),
          onError: Colors.white,
          errorContainer: const Color(0xFFFFDAD6),
          onErrorContainer: const Color(0xFF93000A),
          surface: AppColors.paper,
          onSurface: const Color(0xFF0B1C30),
          onSurfaceVariant: AppColors.slate,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: const Color(0xFFEFF4FF),
          surfaceContainer: const Color(0xFFE5EEFF),
          surfaceContainerHigh: const Color(0xFFDCE9FF),
          surfaceContainerHighest: const Color(0xFFD3E4FE),
          outline: const Color(0xFF757780),
          outlineVariant: AppColors.line,
        );

  final card = dark ? scheme.surfaceContainerLow : Colors.white;
  final radius = BorderRadius.circular(AppRadius.lg);
  final typo = Typography.material2021(platform: TargetPlatform.android);
  final text = (dark ? typo.white : typo.black)
      .apply(fontFamily: AppFonts.body, bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  // The design system's type scale: Mulish for headings, Instrument Sans for
  // everything you read or tap. Body text is 14 rather than the design's 13,
  // so Hindi and the other Indian scripts (drawn by the phone's own fonts)
  // stay easy to read.
  TextStyle? s(TextStyle? t, String family, double size, double line, FontWeight w, double spacing, [Color? color]) =>
      t?.copyWith(
        fontFamily: family,
        fontSize: size,
        height: line / size,
        fontWeight: w,
        letterSpacing: spacing,
        color: color,
      );
  const h = AppFonts.heading, body = AppFonts.body;
  final textTheme = text.copyWith(
    displayLarge: s(text.displayLarge, h, 36, 42, FontWeight.w800, -0.5),
    displayMedium: s(text.displayMedium, h, 32, 38, FontWeight.w800, -0.4),
    displaySmall: s(text.displaySmall, h, 28, 34, FontWeight.w800, -0.3),
    headlineLarge: s(text.headlineLarge, h, 26, 32, FontWeight.w700, -0.2),
    headlineMedium: s(text.headlineMedium, h, 24, 30, FontWeight.w700, -0.2),
    headlineSmall: s(text.headlineSmall, h, 20, 26, FontWeight.w700, -0.1, scheme.onSurface),
    titleLarge: s(text.titleLarge, h, 17, 22, FontWeight.w700, 0, scheme.onSurface),
    titleMedium: s(text.titleMedium, body, 15, 20, FontWeight.w600, 0, scheme.onSurface),
    titleSmall: s(text.titleSmall, body, 14, 18, FontWeight.w600, 0, scheme.onSurface),
    bodyLarge: s(text.bodyLarge, body, 15, 22, FontWeight.w400, 0),
    bodyMedium: s(text.bodyMedium, body, 14, 20, FontWeight.w400, 0),
    bodySmall: s(text.bodySmall, body, 12.5, 18, FontWeight.w400, 0, scheme.onSurfaceVariant),
    labelLarge: s(text.labelLarge, body, 14, 18, FontWeight.w600, 0.1),
    labelMedium: s(text.labelMedium, body, 12, 16, FontWeight.w600, 0.1),
    labelSmall: s(text.labelSmall, body, 11, 14, FontWeight.w500, 0.2),
  );

  // Navy headers carry white text and amber accents, and curve at the
  // bottom onto the page, in both light and dark mode.
  const barBg = AppColors.navy;
  const barFg = Colors.white;

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: AppFonts.body,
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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.xl))),
      titleTextStyle: textTheme.headlineSmall?.copyWith(color: barFg),
      iconTheme: const IconThemeData(color: barFg),
      actionsIconTheme: const IconThemeData(color: barFg),
    ),
    // Back buttons on the navy bars sit in a soft navy square.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: const Icon(Icons.arrow_back, size: 20, color: barFg),
      ),
      closeButtonIconBuilder: (context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: AppColors.navyCard, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: const Icon(Icons.close, size: 20, color: barFg),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: barFg,
      unselectedLabelColor: barFg.withValues(alpha: 0.7),
      indicatorColor: AppColors.amber,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      labelStyle: textTheme.labelLarge,
      unselectedLabelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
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
      titleTextStyle: textTheme.titleMedium,
      subtitleTextStyle: textTheme.bodySmall,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(64, 48),
        backgroundColor: AppColors.amber,
        foregroundColor: const Color(0xFF0B1C30),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        foregroundColor: dark ? scheme.primary : AppColors.navy,
        side: BorderSide(color: dark ? scheme.outline : scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? scheme.tertiary : AppColors.blue,
        textStyle: textTheme.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.amber,
      foregroundColor: const Color(0xFF0B1C30),
      elevation: 2,
      shape: const StadiumBorder(),
      extendedTextStyle: textTheme.labelLarge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: dark ? scheme.primary : AppColors.navy, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(card),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStateProperty.resolveWith((st) => BorderSide(
            color: st.contains(WidgetState.focused) ? (dark ? scheme.primary : AppColors.navy) : scheme.outlineVariant,
            width: st.contains(WidgetState.focused) ? 2 : 1,
          )),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))),
      constraints: const BoxConstraints(minHeight: 48),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
      textStyle: WidgetStatePropertyAll(textTheme.bodyLarge),
      hintStyle: WidgetStatePropertyAll(textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
    ),
    // Filter chips: pills, navy when selected (amber is kept for actions).
    // Two-way switches (Pixels / Centimetres, Photograph / Signature):
    // the chosen side in amber.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? AppColors.amber : card),
        foregroundColor: WidgetStateProperty.resolveWith(
            (st) => st.contains(WidgetState.selected) ? const Color(0xFF0B1C30) : scheme.onSurface),
        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: dark ? scheme.primary : AppColors.navy,
      thumbColor: dark ? scheme.primary : AppColors.navy,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      overlayColor: AppColors.navy.withValues(alpha: 0.1),
      valueIndicatorColor: AppColors.navyDeep,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      selectedColor: dark ? scheme.primary : AppColors.navy,
      checkmarkColor: dark ? scheme.onPrimary : Colors.white,
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
      labelStyle: textTheme.labelMedium?.copyWith(
        color: WidgetStateColor.resolveWith((st) => st.contains(WidgetState.selected)
            ? (dark ? scheme.onPrimary : Colors.white)
            : scheme.onSurface),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      height: 68,
      indicatorColor: AppColors.amber,
      iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
            color: st.contains(WidgetState.selected) ? const Color(0xFF0B1C30) : scheme.onSurfaceVariant,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((st) => textTheme.labelMedium?.copyWith(
            color: st.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
          )),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.amber,
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navyDeep,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      actionTextColor: AppColors.amber,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      titleTextStyle: textTheme.headlineSmall,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant.withValues(alpha: 0.6), space: 1),
    badgeTheme: const BadgeThemeData(backgroundColor: AppColors.amber, textColor: Color(0xFF0B1C30)),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? (dark ? AppColors.blue : AppColors.navy) : null),
    ),
    bannerTheme: MaterialBannerThemeData(backgroundColor: scheme.secondaryContainer),
  );
}
