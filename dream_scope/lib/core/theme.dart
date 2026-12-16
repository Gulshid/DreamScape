import 'package:flutter/material.dart';

const ink = Color(0xff090b16);
const panel = Color(0xff151a2c);
const aurora = Color(0xff8ee8d5);
const lavender = Color(0xffb8a6ff);
const muted = Color(0xffa7b0c8);
const outline = Color(0xff30384e);

ThemeData dreamTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(primary: aurora, onPrimary: ink,
      secondary: lavender, surface: panel, onSurface: Color(0xfff0f1fa), outline: outline),
    scaffoldBackgroundColor: ink);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -1),
      titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: ink, surfaceTintColor: Colors.transparent, centerTitle: false),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: panel,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: outline)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: outline)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: aurora))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: shape, minimumSize: const Size(0, 50))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: shape, minimumSize: const Size(0, 48))),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: panel, indicatorColor: Color(0xff25443f), height: 72),
    dividerTheme: const DividerThemeData(color: outline),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    chipTheme: base.chipTheme.copyWith(side: const BorderSide(color: outline), selectedColor: const Color(0xff25443f)),
  );
}

Color realmColor(String realm) => switch(realm) {
  'Ocean' => const Color(0xff4bbddd), 'Forest' => aurora,
  'Desert' => const Color(0xffffbd87), 'Moon' => const Color(0xffc3d4ee), _ => lavender,
};
IconData realmIcon(String realm) => switch(realm) {
  'Ocean' => Icons.waves, 'Forest' => Icons.forest_outlined,
  'Desert' => Icons.landscape_outlined, 'Moon' => Icons.nights_stay_outlined, _ => Icons.auto_awesome,
};
