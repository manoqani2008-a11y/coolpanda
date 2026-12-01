import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'ayah_screen.dart';

class SurahScreen extends StatelessWidget {
  final int surahId;
  const SurahScreen({super.key, required this.surahId});

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(),
        body: NightBackground(
          child: FutureBuilder<Surah>(
            future: QuranRepository.instance.surah(surahId),
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text("Sura yuklanmadi: ${snap.error}"));
              }
              final s = snap.data;
              if (s == null) return const Center(child: CircularProgressIndicator());
              return ListView(
                padding: EdgeInsets.fromLTRB(
                    20, MediaQuery.paddingOf(context).top + kToolbarHeight, 20, 40),
                children: [
                  Text(s.nameUz, style: AppText.serif(40)),
                  const SizedBox(height: 6),
                  Text(
                    '${s.meaningUz} · ${s.ayahs.length} oyat · ${s.revelation}',
                    style: AppText.ui(15, color: AppColors.dim),
                  ),
                  const SizedBox(height: 22),
                  for (var i = 0; i < s.ayahs.length; i++) ...[
                    _AyahCard(
                      ayah: s.ayahs[i],
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => AyahScreen(surah: s, ayahIndex: i),
                      )),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (s.isDraft) const DraftNotice(),
                ],
              );
            },
          ),
        ),
      );
}

class _AyahCard extends StatelessWidget {
  final Ayah ayah;
  final VoidCallback onTap;
  const _AyahCard({required this.ayah, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      for (final w in ayah.words) Text(w.ar, style: AppText.arabic(28)),
                      AyahNumber(ayah.n),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(ayah.translation, style: AppText.serif(17, italic: true).copyWith(height: 1.45)),
                const SizedBox(height: 8),
                Text("So'zma-so'z ko'rish →",
                    style: AppText.ui(14, color: AppColors.blue, weight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
}
