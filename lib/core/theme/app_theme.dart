import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final textTheme = const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w300,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w400,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w500,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
      titleMedium: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w500,
      ),
      titleSmall: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400),
      bodyMedium: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400),
      bodySmall: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w400),
      labelLarge: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
      labelMedium: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
    );

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
      useMaterial3: true,
      textTheme: textTheme,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFFF1F5F9),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF0F172A),
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: const Color(0xFF0F172A),
          fontWeight: FontWeight.w600,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF0F766E),
        foregroundColor: Colors.white,
      ),
    );
  }
}
