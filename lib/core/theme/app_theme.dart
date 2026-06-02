import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryRed = Color(0xFFE50914);
  static const Color backgroundBlack = Color(0xFF000000);
  static const Color surfaceBlack = Color(0xFF141414);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGrey = Color(0xFFB3B3B3);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundBlack,
      primaryColor: primaryRed,
      colorScheme: const ColorScheme.dark(
        primary: primaryRed,
        secondary: primaryRed,
        surface: surfaceBlack,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textWhite),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceBlack,
        selectedItemColor: textWhite,
        unselectedItemColor: textGrey,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      textTheme: (Platform.environment.containsKey('FLUTTER_TEST')
          ? ThemeData.dark().textTheme
          : GoogleFonts.interTextTheme(ThemeData.dark().textTheme)).copyWith(
        displayLarge: const TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        displayMedium: const TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        displaySmall: const TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        headlineMedium: const TextStyle(color: textWhite, fontWeight: FontWeight.w600),
        headlineSmall: const TextStyle(color: textWhite, fontWeight: FontWeight.w600),
        titleLarge: const TextStyle(color: textWhite, fontWeight: FontWeight.w600),
        bodyLarge: const TextStyle(color: textWhite),
        bodyMedium: const TextStyle(color: textGrey),
      ),
      iconTheme: const IconThemeData(color: textWhite),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textWhite,
          foregroundColor: backgroundBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
