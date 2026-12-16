import 'package:flutter/material.dart';

// Lets any screen switch between light and dark mode (the moon icon on the dashboard uses this)
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.light);

// All the dashboard colors in one place, so every widget picks the right shade
// for light mode or dark mode without repeating if/else everywhere.
class DashTheme {
  final bool isDark;
  const DashTheme._(this.isDark);

  // Reads the current theme from the context and builds the matching palette
  factory DashTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DashTheme._(isDark);
  }

  // Page and surface colors
  Color get background => isDark ? const Color(0xFF0B1114) : const Color(0xFFFDFBF7);
  Color get card => isDark ? const Color(0xFF131C21) : const Color(0xFFFFFFFF);
  Color get border => isDark ? const Color(0xFF1E293B) : const Color(0xFFEFEAE2);
  Color get subtleFill => isDark ? const Color(0xFF0F171B) : const Color(0xFFF7F3EC);

  // Text colors
  Color get text => isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1F2937);
  Color get textMuted => isDark ? const Color(0xFF94A3B8) : const Color(0xFF6B7280);

  // Brand accents
  Color get teal => isDark ? const Color(0xFF0D9488) : const Color(0xFF134E4A);
  Color get tealBright => const Color(0xFF0D9488);
  Color get amber => isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
  Color get coral => const Color(0xFFE07A5F);
  Color get emerald => const Color(0xFF059669);

  // Sidebar
  Color get sidebar => isDark ? const Color(0xFF0B2421) : const Color(0xFF0D3B36);

  // Warning banner (amber)
  Color get bannerFill => isDark ? const Color(0xFF2D2310) : const Color(0xFFFEF3C7);
  Color get bannerText => isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706);
  Color get bannerBorder => isDark ? const Color(0xFF4A3A14) : const Color(0xFFFDE68A);

  // Shimmer skeleton placeholders
  Color get shimmerBase => isDark ? const Color(0xFF1A262E) : const Color(0xFFEBE6DD);
  Color get shimmerHighlight => isDark ? const Color(0xFF283844) : const Color(0xFFF7F4EE);
}
