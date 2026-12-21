import 'package:flutter/material.dart';

import '../models/khata_models.dart';

class AccentOption {
  const AccentOption({
    required this.key,
    required this.label,
    required this.primary,
    required this.dark,
  });

  final String key;
  final String label;
  final Color primary;
  final Color dark;
}

/// Centralized theme &amp; accent factory supporting Dark, Light, and AMOLED.
class AppTheme {
  static const Color payoutAmber = Color(0xFFF59E0B);
  static const Color incomeGreen = Color(0xFF10B981);
  static const Color expenseRed = Color(0xFFF43F5E);
  static const Color billsCyan = Color(0xFF06B6D4);

  static const List<AccentOption> accents = [
    AccentOption(
      key: 'emerald',
      label: 'Emerald',
      primary: Color(0xFF10B981),
      dark: Color(0xFF059669),
    ),
    AccentOption(
      key: 'blue',
      label: 'Ocean Blue',
      primary: Color(0xFF3B82F6),
      dark: Color(0xFF2563EB),
    ),
    AccentOption(
      key: 'violet',
      label: 'Royal Violet',
      primary: Color(0xFF8B5CF6),
      dark: Color(0xFF7C3AED),
    ),
    AccentOption(
      key: 'amber',
      label: 'Amber Gold',
      primary: Color(0xFFF59E0B),
      dark: Color(0xFFD97706),
    ),
  ];

  static AccentOption accentOf(String key) {
    return accents.firstWhere(
      (a) => a.key == key,
      orElse: () => accents.first,
    );
  }

  static ThemeData build(AppThemeChoice choice, String accentKey) {
    final accent = accentOf(accentKey);
    final isLight = choice == AppThemeChoice.light;
    final isAmoled = choice == AppThemeChoice.amoled;

    final bg = isLight
        ? const Color(0xFFF4F6FA)
        : (isAmoled ? const Color(0xFF000000) : const Color(0xFF0B1220));
    final card = isLight
        ? const Color(0xFFFFFFFF)
        : (isAmoled ? const Color(0xFF0C0C0E) : const Color(0xFF141E33));
    final border = isLight
        ? const Color(0xFF0F172A).withValues(alpha: 0.09)
        : Colors.white.withValues(alpha: isAmoled ? 0.14 : 0.10);

    final scheme = ColorScheme.fromSeed(
      seedColor: accent.primary,
      brightness: isLight ? Brightness.light : Brightness.dark,
      primary: accent.primary,
      secondary: payoutAmber,
      surface: card,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? const Color(0xFFEEF2F7) : const Color(0xFF0A1020),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight
            ? Colors.white
            : (isAmoled ? Colors.black : const Color(0xFF0D1526)),
        indicatorColor: accent.primary.withValues(alpha: 0.16),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent.primary;
          return Colors.grey.withValues(alpha: 0.35);
        }),
      ),
    );
  }
}
