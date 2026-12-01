import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'state/app_state.dart';

/// Rang palitrasi. Tungi rejim — asosiy; kunduzgi — o'qish uchun yorug' variant.
class Pal {
  final Color bg, bg2, card, ink, dim, blue, gold, line, glowText, violet;
  final bool light;
  const Pal({
    required this.bg,
    required this.bg2,
    required this.card,
    required this.ink,
    required this.dim,
    required this.blue,
    required this.gold,
    required this.line,
    required this.glowText,
    required this.violet,
    required this.light,
  });

  static const night = Pal(
    bg: Color(0xFF070D22),
    bg2: Color(0xFF13224D),
    card: Color(0xFF0C1636),
    ink: Color(0xFFE8EEFC),
    dim: Color(0xFF8D9BC4),
    blue: Color(0xFF6CB8FF),
    gold: Color(0xFFFFC27A),
    line: Color(0xFF24345F),
    glowText: Color(0xFFCFE8FF),
    violet: Color(0xFFC896FF),
    light: false,
  );

  static const day = Pal(
    bg: Color(0xFFF6F3EC),
    bg2: Color(0xFFE6EEFB),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF14213D),
    dim: Color(0xFF5A6687),
    blue: Color(0xFF1F5FC9),
    gold: Color(0xFFA0621A),
    line: Color(0xFFD9DEEA),
    glowText: Color(0xFF0E2A66),
    violet: Color(0xFF6B3FB5),
    light: true,
  );

  static Pal of(BuildContext context) => AppScope.of(context).light ? day : night;
}

/// Qur'on matni shrifti: ilova ichidagi Amiri Quran (bo'lsa), aks holda Google Fonts Amiri.
String? quranFontFamily;

class AppText {
  static TextStyle arabic(double size, {required Color color}) {
    final fallback = GoogleFonts.amiri(fontSize: size, height: 1.9, color: color);
    if (quranFontFamily == null) return fallback;
    return TextStyle(
      fontFamily: quranFontFamily,
      fontFamilyFallback: [if (fallback.fontFamily != null) fallback.fontFamily!],
      fontSize: size,
      height: 1.9,
      color: color,
    );
  }

  static TextStyle serif(double size, {required Color color, bool italic = false}) =>
      GoogleFonts.lora(
        fontSize: size,
        height: 1.25,
        color: color,
        fontWeight: FontWeight.w500,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      );

  static TextStyle ui(double size, {required Color color, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.manrope(fontSize: size, color: color, fontWeight: weight);
}

ThemeData buildTheme(Pal p) {
  final base = ThemeData(
    brightness: p.light ? Brightness.light : Brightness.dark,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.blue,
      brightness: p.light ? Brightness.light : Brightness.dark,
      surface: p.bg,
      primary: p.blue,
    ),
    scaffoldBackgroundColor: p.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: p.ink,
      displayColor: p.ink,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: p.ink,
    ),
  );
}

/// Butun ekran fonidagi gradient.
class NightBackground extends StatelessWidget {
  final Widget child;
  const NightBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -1.2),
          radius: 1.4,
          colors: [p.bg2, p.bg],
        ),
      ),
      child: child,
    );
  }
}
