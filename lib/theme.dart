import 'package:flutter/material.dart';

class C {
  static const navy = Color(0xFF0B1F4B);
  static const blue = Color(0xFF1E88E5);
  static const sky = Color(0xFF4FA8E0);
  static const teal = Color(0xFF26B5A3);
  static const green = Color(0xFF3BB273);
  static const orange = Color(0xFFF08A3C);
  static const yellow = Color(0xFFF5B83D);
  static const purple = Color(0xFF8E6FD8);
  static const red = Color(0xFFE5483F);

  // Quiz answer tiles: amber box, white letter badge, navy label.
  static const amber = Color(0xFFFFC94B);
  static const answerGreen = Color(0xFF7BC67E);
  static const answerRed = Color(0xFFEF6A6E);
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

Color cardColor(BuildContext c) =>
    isDark(c) ? const Color(0xFF1A2440) : Colors.white;

Color subText(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.6);

/// Dark-aware ink for labels/text that were hard-coded navy: white in dark
/// mode, navy in light mode.
Color ink(BuildContext c) => isDark(c) ? Colors.white : C.navy;

/// App-wide light sky-blue backdrop used by every screen.
const kAppBackground = Color(0xFFAEDDFF);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.blue,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: kAppBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: C.navy,
      foregroundColor: Colors.white,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? C.blue
            : const Color(0xFF9FB6C9),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
  );
}
