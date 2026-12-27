import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color forest = Color(0xFF176B52);
  static const Color mint = Color(0xFFE7F5EE);
  static const Color ink = Color(0xFF17251F);
  static const Color muted = Color(0xFF748179);
  static const Color canvas = Color(0xFFF7F9F7);

  static ThemeData get light {
    const radius = BorderRadius.all(Radius.circular(14));
    return ThemeData(
      useMaterial3: true,
      colorScheme:
          ColorScheme.fromSeed(seedColor: forest, brightness: Brightness.light),
      scaffoldBackgroundColor: canvas,
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        titleTextStyle:
            TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: Color(0xFFE2E9E4))),
        enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: Color(0xFFE2E9E4))),
        focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: forest, width: 1.5)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: forest)),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: forest, foregroundColor: Colors.white),
    );
  }
}
