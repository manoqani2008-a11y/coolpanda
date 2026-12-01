import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';

/// Oyat raqami (doira ichida arabcha raqam).
class AyahNumber extends StatelessWidget {
  final int n;
  final double size;
  const AyahNumber(this.n, {super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: p.blue, width: 1.5),
      ),
      child: Text(
        arabicDigits(n),
        style: AppText.arabic(size * .42, color: p.blue).copyWith(height: 1.1),
      ),
    );
  }
}

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-.3, -.3),
            colors: [Colors.white, Color(0xFF9FD2FF), Color(0xFF2B6FD6)],
            stops: [0, .35, 1],
          ),
          boxShadow: [BoxShadow(color: Color(0x884EA3FF), blurRadius: 18)],
        ),
      );
}

class InfoBox extends StatelessWidget {
  final String title;
  final Widget child;
  const InfoBox({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.ui(13, color: p.dim, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Sahifa sarlavhasi: kichik ustki yozuv + katta sarlavha + izoh.
class PageHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String subtitle;
  const PageHeader({super.key, required this.eyebrow, required this.title, this.subtitle = ''});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: AppText.ui(12, color: p.blue, weight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(title, style: AppText.serif(34, color: p.ink)),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(subtitle, style: AppText.ui(15, color: p.dim)),
        ],
      ],
    );
  }
}

class SourceNote extends StatelessWidget {
  final String text;
  const SourceNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(text, style: AppText.ui(12, color: Pal.of(context).dim)),
      );
}

/// Ma'lumot yuklanayotganini yoki xatoni ko'rsatadi.
class Loading extends StatelessWidget {
  final Object? error;
  const Loading({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    if (error == null) return Center(child: CircularProgressIndicator(color: p.blue));
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text("Ma'lumot yuklanmadi: $error",
            textAlign: TextAlign.center, style: AppText.ui(15, color: p.dim)),
      ),
    );
  }
}
