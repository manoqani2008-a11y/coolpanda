import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF070D22);
  static const bg2 = Color(0xFF0D1838);
  static const card = Color(0xFF0C1636);
  static const ink = Color(0xFFE8EEFC);
  static const dim = Color(0xFF8D9BC4);
  static const blue = Color(0xFF6CB8FF);
  static const gold = Color(0xFFFFC27A);
  static const line = Color(0xFF24345F);
  static const glowText = Color(0xFFCFE8FF);
}

class AppText {
  /// Qur'on matni. Keyinroq "Amiri Quran" yoki KFGQPC Uthmani shriftini
  /// assets/fonts ga qo'shib, internetsiz ishlaydigan qilamiz.
  static TextStyle arabic(double size, {Color color = AppColors.ink}) =>
      GoogleFonts.amiri(fontSize: size, height: 1.9, color: color);

  static TextStyle serif(double size,
          {Color color = AppColors.ink, bool italic = false}) =>
      GoogleFonts.lora(
        fontSize: size,
        height: 1.2,
        color: color,
        fontWeight: FontWeight.w500,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );

  static TextStyle ui(double size,
          {Color color = AppColors.ink,
          FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.manrope(fontSize: size, color: color, fontWeight: weight);
}

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
      surface: AppColors.bg,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.ink,
    ),
  );
}

/// Butun ekran fonidagi tungi gradient.
class NightBackground extends StatelessWidget {
  final Widget child;
  const NightBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -1.2),
            radius: 1.4,
            colors: [Color(0xFF13224D), AppColors.bg],
          ),
        ),
        child: child,
      );
}
