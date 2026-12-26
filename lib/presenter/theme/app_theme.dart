import 'package:material_ui/material_ui.dart';

import '../motion/routes.dart';
import 'palette.dart';

abstract final class Fonts {
  static const display = 'Alexandria';
  static const body = 'IBM Plex Sans Arabic';
}

abstract final class AppTheme {
  static ThemeData of(Palette p) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.plum,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
    ).copyWith(primary: p.plum, secondary: p.saffron, surface: p.surface, error: p.reject);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: p.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: p.paper,
      fontFamily: Fonts.body,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: [p],
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FluidPageTransitionsBuilder(),
        TargetPlatform.iOS: FluidPageTransitionsBuilder(),
      }),
    );

    final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink, fontFamily: Fonts.body);
    return base.copyWith(
      textTheme: text.copyWith(
        displaySmall: text.displaySmall?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w600),
        headlineSmall: text.headlineSmall?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w600),
        titleLarge: text.titleLarge?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w600),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.plum,
        selectionColor: p.plum.withValues(alpha: 0.2),
        selectionHandleColor: p.plum,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.plum),
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    );
  }
}

/// Text styles used across the app, so every screen reads the same.
abstract final class T {
  static TextStyle hero(Palette p) => TextStyle(
      fontFamily: Fonts.display, fontSize: 38, fontWeight: FontWeight.w600, color: p.ink, height: 1.1, letterSpacing: -0.5);
  static TextStyle title(Palette p) =>
      TextStyle(fontFamily: Fonts.display, fontSize: 22, fontWeight: FontWeight.w600, color: p.ink, height: 1.25);
  static TextStyle section(Palette p) =>
      TextStyle(fontFamily: Fonts.display, fontSize: 16, fontWeight: FontWeight.w600, color: p.ink, height: 1.3);
  static TextStyle number(Palette p, {double size = 18}) =>
      TextStyle(fontFamily: Fonts.display, fontSize: size, fontWeight: FontWeight.w600, color: p.ink, height: 1.15);
  static TextStyle body(Palette p) => TextStyle(fontFamily: Fonts.body, fontSize: 15, color: p.ink, height: 1.5);
  static TextStyle label(Palette p) =>
      TextStyle(fontFamily: Fonts.body, fontSize: 13, fontWeight: FontWeight.w500, color: p.inkSoft, height: 1.4);
  static TextStyle small(Palette p) => TextStyle(fontFamily: Fonts.body, fontSize: 12, color: p.inkFaint, height: 1.4);
}
