import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4B2E83);
  static const Color primaryDark = Color(0xFF361F63);
  static const Color primarySoft = Color(0xFFF3EFFA);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldSoft = Color(0xFFFDF6E3);
  static const Color goldText = Color(0xFF856404);
  static const Color background = Color(0xFFF8F8FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textMuted = Color(0xFF6B6875);
  static const Color border = Color(0xFFE5E4EA);
  static const Color green = Color(0xFF1E7E55);
  static const Color greenSoft = Color(0xFFE9F6EF);
  static const Color rose = Color(0xFFC4325B);
  static const Color roseSoft = Color(0xFFFCECF0);
  static const Color teal = Color(0xFF1E6F8C);
  static const Color amber = Color(0xFFB55D22);

  static Color accentColor(String themeKey) {
    switch (themeKey) {
      case 'teal':
        return teal;
      case 'amber':
        return amber;
      case 'green':
        return green;
      case 'purple':
      default:
        return primary;
    }
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.gold,
        surface: AppColors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 13.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color bgColor;
  final Color textColor;
  final double fontSize;
  final EdgeInsets padding;

  const StatusPill({
    super.key,
    required this.text,
    required this.bgColor,
    required this.textColor,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
