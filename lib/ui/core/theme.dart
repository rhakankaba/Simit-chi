import 'package:flutter/material.dart';

/// Klasik Türk kıraathanesi renk paletine sahip mobil uygulama teması.
class KiraathaneTheme {
  KiraathaneTheme._();

  static const Color bgDark = Color(0xFF1C120B);
  static const Color cardDark = Color(0xFF2B1C12);
  static const Color cardBorder = Color(0xFF5C402C);
  static const Color amberGold = Color(0xFFD97706);
  static const Color creamText = Color(0xFFFDE68A);
  static const Color warmSubtext = Color(0xFFD6B38C);
  static const Color teaRed = Color(0xFFDC2626);
  static const Color baizeGreen = Color(0xFF1F6F46);

  static ThemeData get themeData {
    final scheme = ColorScheme.fromSeed(
      seedColor: amberGold,
      brightness: Brightness.dark,
      surface: bgDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bgDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF24160D),
        foregroundColor: creamText,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: amberGold,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
