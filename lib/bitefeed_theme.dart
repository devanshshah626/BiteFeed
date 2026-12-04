import 'package:material_ui/material_ui.dart';

ThemeData biteFeedTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff285c49),
        brightness: brightness,
      ).copyWith(
        surface: isDark ? const Color(0xff171e1b) : const Color(0xfff7f6f0),
        onSurface: isDark ? const Color(0xffedf3ec) : const Color(0xff192b23),
        outlineVariant: isDark
            ? const Color(0xff3e4b44)
            : const Color(0xffdce1d7),
        primary: isDark ? const Color(0xffa8d6bf) : const Color(0xff254f3d),
        onPrimary: isDark ? const Color(0xff103728) : Colors.white,
        secondary: isDark ? const Color(0xffffb69d) : const Color(0xffa3422a),
        secondaryContainer: isDark
            ? const Color(0xff4b3026)
            : const Color(0xfffbe6dc),
        onSecondaryContainer: isDark
            ? const Color(0xffffdaca)
            : const Color(0xff792e1b),
        surfaceContainerLow: isDark ? const Color(0xff222b26) : Colors.white,
      );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'DM Sans');
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(
        fontFamily: 'Fraunces',
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontFamily: 'Fraunces',
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontFamily: 'Fraunces'),
      titleLarge: text.titleLarge?.copyWith(fontFamily: 'Fraunces'),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.secondaryContainer,
      height: 66,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
    ),
  );
}
