import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';

/// Oyat raqami (doira ichida arabcha raqam).
class AyahNumber extends StatelessWidget {
  final int n;
  final double size;
  const AyahNumber(this.n, {super.key, this.size = 30});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.blue, width: 1.5),
        ),
        child: Text(
          arabicDigits(n),
          style: AppText.arabic(size * .45, color: AppColors.blue).copyWith(height: 1.1),
        ),
      );
}

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: Alignment(-.3, -.3),
                colors: [Colors.white, Color(0xFF9FD2FF), Color(0xFF2B6FD6)],
                stops: [0, .35, 1],
              ),
              boxShadow: [BoxShadow(color: Color(0x884EA3FF), blurRadius: 18)],
            ),
          ),
          const SizedBox(width: 10),
          Text("Ma'no", style: AppText.ui(20, weight: FontWeight.w800)),
        ],
      );
}

class InfoBox extends StatelessWidget {
  final String title;
  final Widget child;
  const InfoBox({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.ui(13, color: AppColors.dim, weight: FontWeight.w600)),
            const SizedBox(height: 6),
            child,
          ],
        ),
      );
}

class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text(
          "Tarjima va izohlar qoralama. Chiqarishdan oldin ulamo tomonidan tekshiriladi.",
          style: AppText.ui(13, color: AppColors.dim),
        ),
      );
}
