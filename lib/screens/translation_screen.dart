import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'quran_list_screen.dart';
import 'shell.dart';

/// "Tarjima": tanlangan suraning barcha oyatlari — arabcha matn, o'zbekcha tarjima va izoh.
class TranslationScreen extends StatefulWidget {
  const TranslationScreen({super.key});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  int? _surahId;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final id = _surahId ?? st.surah;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return SafeArea(
      child: FutureBuilder<Surah>(
        future: QuranRepository.instance.surah(id),
        builder: (context, snap) {
          final s = snap.data;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 20, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PageHeader(
                        eyebrow: 'TARJIMA',
                        title: "Ma'nolar tarjimasi",
                        subtitle: "Oyatni bossangiz, o'qish ekranida ochiladi.",
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final v = await showSurahPicker(context);
                          if (v != null) setState(() => _surahId = v);
                        },
                        icon: const Icon(Icons.expand_more),
                        label: Text(s == null ? '…' : '${s.id}. ${s.nameUz}'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          side: BorderSide(color: p.line),
                          foregroundColor: p.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (s == null)
                SliverFillRemaining(child: Loading(error: snap.error))
              else ...[
                if (s.showBasmala)
                  SliverToBoxAdapter(
                    child: Text(basmala,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppText.arabic(26, color: p.dim)),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 8, 20, 12),
                  sliver: SliverList.builder(
                    itemCount: s.ayahs.length,
                    itemBuilder: (context, i) => _AyahRow(
                      surah: s,
                      ayah: s.ayahs[i],
                      fontScale: st.fontScale,
                      onTap: () {
                        st.setPosition(s.id, s.ayahs[i].n);
                        Shell.go(context, 0);
                      },
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 0, 20, 32),
                  sliver: SliverToBoxAdapter(child: SourceNote(s.sourceLabel)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AyahRow extends StatelessWidget {
  final Surah surah;
  final Ayah ayah;
  final double fontScale;
  final VoidCallback onTap;
  const _AyahRow(
      {required this.surah, required this.ayah, required this.fontScale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final saved = st.isSaved(surah.id, ayah.n);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: p.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AyahNumber(ayah.n, size: 30),
                    const Spacer(),
                    IconButton(
                      tooltip: saved ? 'Saqlanganlardan olish' : 'Saqlash',
                      onPressed: () => st.toggleBookmark(surah.id, ayah.n),
                      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                          color: saved ? p.gold : p.dim),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(ayah.arabic,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: AppText.arabic(28 * fontScale, color: p.ink)),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(ayah.translation,
                      style: AppText.ui(16, color: p.ink).copyWith(height: 1.55)),
                ),
                if (ayah.footnote.isNotEmpty)
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text('Izoh', style: AppText.ui(14, color: p.blue, weight: FontWeight.w600)),
                      children: [
                        Text(ayah.footnote,
                            style: AppText.ui(14, color: p.dim).copyWith(height: 1.55)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
