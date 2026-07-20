import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const primaryRed = Color(0xFFE53935);
const darkRed = Color(0xFFB71C1C);
const lightRed = Color(0xFFFF6B6B);

const bgDark = Color(0xFF0F0F0F);
const surfaceDark = Color(0xFF1A1A1A);
const surfaceVariant = Color(0xFF2A2A2A);

const bgLight = Color(0xFFF2F2F2);
const surfaceLight = Color(0xFFFFFFFF);
const surfaceVariantLight = Color(0xFFEEEEEE);
const softGray = Color(0xFFF0F0F0);

final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bgDark,
  textTheme:
  GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
  colorScheme: const ColorScheme.dark(
    primary: primaryRed,
    secondary: lightRed,
    surface: surfaceDark,
    error: Color(0xFFCF6679),
  ),
  cardTheme: CardThemeData(
    color: surfaceDark,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16)),
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryRed,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      minimumSize: const Size(double.infinity, 52),
      textStyle: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryRed,
      side: const BorderSide(color: primaryRed),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      minimumSize: const Size(double.infinity, 52),
      textStyle: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: surfaceVariant,
    border:
    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: primaryRed, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF3D3D3D)),
    ),
    labelStyle:
    GoogleFonts.poppins(color: const Color(0xFFB0B0B0)),
  ),
);

final lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: bgLight,
  textTheme:
  GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
  colorScheme: const ColorScheme.light(
    primary: primaryRed,
    secondary: darkRed,
    surface: surfaceLight,
    error: primaryRed,
  ),
  cardTheme: CardThemeData(
    color: surfaceLight,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16)),
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryRed,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      minimumSize: const Size(double.infinity, 52),
      textStyle: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryRed,
      side: const BorderSide(color: primaryRed),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)),
      minimumSize: const Size(double.infinity, 52),
      textStyle: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: surfaceLight,
    border:
    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: primaryRed, width: 2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFDDDDDD)),
    ),
    labelStyle:
    GoogleFonts.poppins(color: const Color(0xFF888888)),
  ),
);