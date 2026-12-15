import 'package:flutter/material.dart';

// All the app colors live here in one place so everything stays consistent
class AppColors {
  AppColors._(); // Stops anyone from creating an instance of this class

  // Main brand colors
  static const Color primary = Color(0xFF009488); // Main teal color
  static const Color secondary = Color(0xFF2563EB); // Bright royal blue
  static const Color accent = Color(0xFF2DD4BF); // Light mint highlight

  // Screen background colors
  static const Color darkBackground = Color(0xFF0B172A); // Deep navy for splash/dark sections
  static const Color lightBackground = Color(
    0xFFF8FAFC,
  ); // Soft off-white so the screen feels clean

  // Text and neutral colors
  static const Color white = Colors.white;
  static const Color textDark = Color(
    0xFF0F172A,
  ); // Dark slate for titles and main text
  static const Color textGrey = Color(
    0xFF64748B,
  ); // Softer grey for subtitles and descriptions
}
