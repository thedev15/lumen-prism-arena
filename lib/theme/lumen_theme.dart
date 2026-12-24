import 'package:material_ui/material_ui.dart';

/// LUMEN — Prism Arena palette: brilliant white surfaces, prismatic accents,
/// dark ink text. Everything stays in one place so screens never hard-code hex.
class LumenColors {
  LumenColors._();

  // Core ink + surfaces
  static const Color ink = Color(0xFF1B1B2F);
  static const Color inkSoft = Color(0xFF4A4A63);
  static const Color pearl = Color(0xFFFFFBF5);
  static const Color ivory = Color(0xFFFFFFFF);
  static const Color mist = Color(0xFFF6F1FF);
  static const Color line = Color(0xFFEDE6F5);

  // Prismatic accents
  static const Color violet = Color(0xFF7C5CFF);
  static const Color cyan = Color(0xFF2AD1E0);
  static const Color pink = Color(0xFFFF5CA8);
  static const Color amber = Color(0xFFFFB443);
  static const Color mint = Color(0xFF2FD3A0);
  static const Color coral = Color(0xFFFF7A6E);

  // Semantic extras
  static const Color shadow = Color(0x14201B3A);
  static const Color locked = Color(0xFFB6AEC9);
  static const Color starBright = Color(0xFFFFC24D);
  static const Color starDim = Color(0xFFE6DFF2);
  static const Color danger = Color(0xFFE2544A);

  static const List<Color> prismStops = <Color>[violet, pink, amber];

  static const LinearGradient prismGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[violet, pink, amber],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFFF3ECFF), Color(0xFFFFF6FA), Color(0xFFFFF3E4)],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF2FD3A0), Color(0xFF2AD1E0)],
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0xFF2AD1E0), Color(0xFF7C5CFF)],
  );

  /// Soft prismatic glow used behind cards and the arena stage.
  static const RadialGradient prismGlow = RadialGradient(
    colors: <Color>[Color(0x33FF5CA8), Color(0x00FF5CA8)],
    radius: 0.9,
  );

  /// Layered card elevation that reads as light, not grey sludge.
  static List<BoxShadow> softShadow({double y = 10, double blur = 24}) =>
      <BoxShadow>[
        BoxShadow(
          color: shadow,
          offset: Offset(0, y),
          blurRadius: blur,
          spreadRadius: -4,
        ),
      ];
}

class LumenTheme {
  LumenTheme._();

  static const String _displayFamily = 'Georgia';

  static ThemeData light() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: LumenColors.violet,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEDE7FF),
      onPrimaryContainer: LumenColors.ink,
      secondary: LumenColors.pink,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFE8F2),
      onSecondaryContainer: LumenColors.ink,
      tertiary: LumenColors.cyan,
      onTertiary: LumenColors.ink,
      tertiaryContainer: Color(0xFFDDF8FB),
      onTertiaryContainer: LumenColors.ink,
      error: LumenColors.danger,
      onError: Colors.white,
      surface: LumenColors.pearl,
      onSurface: LumenColors.ink,
      surfaceContainerHighest: LumenColors.mist,
      onSurfaceVariant: LumenColors.inkSoft,
      outline: LumenColors.line,
      outlineVariant: LumenColors.line,
      shadow: LumenColors.shadow,
      scrim: LumenColors.ink,
    );

    final ThemeData base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: LumenColors.pearl,
      canvasColor: LumenColors.pearl,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      fontFamily: 'Roboto',
    );

    final TextTheme text = _textTheme(base.textTheme);

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: LumenColors.pearl,
        surfaceTintColor: Colors.transparent,
        foregroundColor: LumenColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        iconTheme: const IconThemeData(color: LumenColors.ink, size: 22),
      ),
      cardTheme: CardThemeData(
        color: LumenColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: LumenColors.line, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: const DividerThemeData(
        color: LumenColors.line,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LumenColors.violet,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          textStyle: text.labelLarge,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LumenColors.ink,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: text.labelLarge,
          side: const BorderSide(color: LumenColors.line, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LumenColors.violet,
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: LumenColors.ink,
          highlightColor: LumenColors.mist,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LumenColors.ivory,
        selectedColor: const Color(0xFFEDE7FF),
        disabledColor: LumenColors.mist,
        side: const BorderSide(color: LumenColors.line),
        labelStyle: text.labelMedium,
        secondaryLabelStyle: text.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LumenColors.ivory,
        hintStyle: text.bodyMedium?.copyWith(color: LumenColors.locked),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: LumenColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: LumenColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: LumenColors.violet, width: 1.6),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LumenColors.violet,
        linearTrackColor: LumenColors.mist,
        circularTrackColor: LumenColors.mist,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LumenColors.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: LumenColors.pearl,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: LumenColors.pearl,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LumenColors.ivory,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFEDE7FF),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return IconThemeData(
              size: 24,
              color: selected ? LumenColors.violet : LumenColors.inkSoft,
            );
          },
        ),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return (text.labelMedium ?? const TextStyle()).copyWith(
              color: selected ? LumenColors.violet : LumenColors.inkSoft,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            );
          },
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: LumenColors.ivory,
        indicatorColor: const Color(0xFFEDE7FF),
        selectedIconTheme:
            const IconThemeData(color: LumenColors.violet, size: 24),
        unselectedIconTheme:
            const IconThemeData(color: LumenColors.inkSoft, size: 24),
        selectedLabelTextStyle:
            text.labelMedium?.copyWith(color: LumenColors.violet),
        unselectedLabelTextStyle:
            text.labelMedium?.copyWith(color: LumenColors.inkSoft),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? Colors.white
              : LumenColors.locked,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? LumenColors.violet
              : LumenColors.mist,
        ),
        trackOutlineColor:
            const WidgetStatePropertyAll<Color>(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: LumenColors.violet,
        inactiveTrackColor: LumenColors.mist,
        thumbColor: LumenColors.violet,
        overlayColor: LumenColors.violet.withValues(alpha: 0.12),
        trackHeight: 6,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: LumenColors.ink,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: text.bodySmall?.copyWith(color: Colors.white),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: LumenColors.inkSoft,
        textColor: LumenColors.ink,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    TextStyle? display(TextStyle? s, double size, double spacing) => s?.copyWith(
          fontFamily: _displayFamily,
          fontSize: size,
          letterSpacing: spacing,
          fontWeight: FontWeight.w700,
          color: LumenColors.ink,
          height: 1.15,
        );

    return base.copyWith(
      displayLarge: display(base.displayLarge, 54, -0.6),
      displayMedium: display(base.displayMedium, 42, -0.5),
      displaySmall: display(base.displaySmall, 34, -0.4),
      headlineLarge: display(base.headlineLarge, 30, -0.3),
      headlineMedium: display(base.headlineMedium, 26, -0.2),
      headlineSmall: display(base.headlineSmall, 22, -0.1),
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: _displayFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: LumenColors.ink,
        height: 1.2,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: LumenColors.ink,
        letterSpacing: -0.1,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: LumenColors.ink,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        color: LumenColors.ink,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.45,
        color: LumenColors.inkSoft,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.4,
        color: LumenColors.inkSoft,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: LumenColors.ink,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: LumenColors.ink,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: LumenColors.inkSoft,
      ),
    );
  }
}
