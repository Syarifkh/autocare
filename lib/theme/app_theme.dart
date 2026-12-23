import 'package:flutter/material.dart';

class AppTheme {
  // Warna utama: navy dalam
  static const Color primary = Color(0xFF1F2A44);
  static const Color primaryLight = Color(0xFF3B4C73);
  static const Color primarySoft = Color(0xFFE9ECF3);

  // Aksen: emas lembut (champagne)
  static const Color accent = Color(0xFFB8935A);
  static const Color accentLight = Color(0xFFE6CC96);
  static const Color accentSoft = Color(0xFFF7F0E0);
  static const Color accentBorder = Color(0xFFE8D6AE);
  static const Color accentDark = Color(0xFF7A5A1E);

  // Latar, teks, garis
  static const Color background = Color(0xFFF8F5EF);
  static const Color darkText = Color(0xFF1B2236);
  static const Color secondaryText = Color(0xFF7C8091);
  static const Color border = Color(0xFFE9E3D6);

  // Status
  static const Color success = Color(0xFF4E8F72);
  static const Color danger = Color(0xFFB5483F);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      secondary: accent,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: accentSoft,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? primary : secondaryText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : secondaryText,
          );
        }),
      ),
      fontFamily: 'Roboto',
    );
  }
}