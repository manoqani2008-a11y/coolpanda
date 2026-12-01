import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'surah_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: NightBackground(
          child: SafeArea(
            child: FutureBuilder<List<SurahInfo>>(
              future: QuranRepository.instance.index(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text("Ma'lumot yuklanmadi: ${snap.error}"));
                }
                final list = snap.data;
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Logo(),
                            const SizedBox(height: 28),
                            Text("Har bir so'zni tushun", style: AppText.serif(34)),
                            const SizedBox(height: 8),
                            Text(
                              "Surani tanlang — oyatlar so'zma-so'z, ma'nosi va o'zagi bilan ochiladi.",
                              style: AppText.ui(15, color: AppColors.dim),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    if (list == null)
                      const SliverFillRemaining(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) => _SurahTile(info: list[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
}

class _SurahTile extends StatelessWidget {
  final SurahInfo info;
  const _SurahTile({required this.info});

  @override
  Widget build(BuildContext context) {
    final enabled = info.available;
    return Opacity(
      opacity: enabled ? 1 : .45,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled
              ? () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SurahScreen(surahId: info.id),
                  ))
              : () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tez orada qo\'shiladi')),
                  ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                AyahNumber(info.id, size: 38),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info.nameUz, style: AppText.ui(17, weight: FontWeight.w600)),
                      Text(
                        '${info.meaningUz} · ${info.ayahCount} oyat${enabled ? '' : ' · tez orada'}',
                        style: AppText.ui(13, color: AppColors.dim),
                      ),
                    ],
                  ),
                ),
                Text(info.nameAr, style: AppText.arabic(24, color: AppColors.glowText)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
