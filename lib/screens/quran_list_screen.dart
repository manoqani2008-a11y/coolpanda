import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

/// "Qur'on": 114 sura ro'yxati, davom etish, sura va oyat ma'nosi bo'yicha qidiruv.
class QuranListScreen extends StatefulWidget {
  const QuranListScreen({super.key});

  @override
  State<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends State<QuranListScreen> {
  final _q = TextEditingController();
  bool _ayahMode = false;
  List<(Surah, Ayah)> _hits = [];
  bool _searching = false;
  int _searchGen = 0;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _searchAyahs() async {
    final q = _q.text.trim().toLowerCase();
    final gen = ++_searchGen;
    if (q.length < 3) {
      setState(() => _hits = []);
      return;
    }
    setState(() {
      _searching = true;
      _hits = [];
    });
    final list = await QuranRepository.instance.index();
    final out = <(Surah, Ayah)>[];
    for (final info in list) {
      if (!info.available) continue;
      final s = await QuranRepository.instance.surah(info.id);
      for (final a in s.ayahs) {
        if (a.translation.toLowerCase().contains(q)) out.add((s, a));
        if (out.length >= 60) break;
      }
      if (gen != _searchGen) return;
      if (out.length >= 60) break;
    }
    if (mounted && gen == _searchGen) {
      setState(() {
        _hits = out;
        _searching = false;
      });
    }
  }

  void _open(int surah, int ayah) {
    AppScope.read(context).setPosition(surah, ayah);
    Shell.go(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    return SafeArea(
      child: FutureBuilder<List<SurahInfo>>(
        future: QuranRepository.instance.index(),
        builder: (context, snap) {
          final list = snap.data;
          if (list == null) return Loading(error: snap.error);
          final q = _q.text.trim().toLowerCase();
          final filtered = q.isEmpty
              ? list
              : list
                  .where((s) =>
                      s.nameUz.toLowerCase().contains(q) ||
                      s.nameAr.contains(_q.text.trim()) ||
                      '${s.id}' == q)
                  .toList();
          final cur = list.where((s) => s.id == st.surah).firstOrNull;
          return ListView(
            padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 20, 20, 32),
            children: [
              PageHeader(
                eyebrow: "QUR'ONI KARIM",
                title: '${list.length} sura',
                subtitle: "Surani tanlang yoki oyat ma'nosidan izlang.",
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _q,
                onChanged: (_) {
                  if (!_ayahMode) setState(() {});
                },
                onSubmitted: (_) {
                  if (_ayahMode) _searchAyahs();
                },
                textInputAction: TextInputAction.search,
                style: AppText.ui(16, color: p.ink),
                decoration: InputDecoration(
                  hintText: _ayahMode ? "Oyat ma'nosidan izlash…" : 'Sura nomi yoki raqami…',
                  hintStyle: AppText.ui(16, color: p.dim),
                  prefixIcon: Icon(Icons.search, color: p.dim),
                  filled: true,
                  fillColor: p.card,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: p.line)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(color: p.line)),
                  suffixIcon: _ayahMode
                      ? IconButton(
                          tooltip: 'Izlash',
                          onPressed: _searchAyahs,
                          icon: Icon(Icons.arrow_forward, color: p.blue))
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Suralar')),
                  ButtonSegment(value: true, label: Text('Oyatlar')),
                ],
                selected: {_ayahMode},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _ayahMode = v.first),
              ),
              const SizedBox(height: 16),
              if (cur != null && !_ayahMode)
                _ContinueCard(info: cur, ayah: st.ayah, onTap: () => _open(cur.id, st.ayah)),
              const SizedBox(height: 12),
              if (_ayahMode) ...[
                if (_searching)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator(color: p.blue)),
                  ),
                if (!_searching && _hits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      q.length < 3
                          ? "Kamida 3 harf yozing va izlash tugmasini bosing."
                          : 'Hech narsa topilmadi.',
                      textAlign: TextAlign.center,
                      style: AppText.ui(15, color: p.dim),
                    ),
                  ),
                for (final (s, a) in _hits)
                  _AyahHit(surah: s, ayah: a, onTap: () => _open(s.id, a.n)),
              ] else
                for (final s in filtered)
                  _SurahTile(
                    info: s,
                    read: st.progress[s.id] ?? 0,
                    onTap: s.available ? () => _open(s.id, 1) : null,
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final SurahInfo info;
  final int ayah;
  final VoidCallback onTap;
  const _ContinueCard({required this.info, required this.ayah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Material(
      color: p.blue.withValues(alpha: .10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.blue.withValues(alpha: .35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DAVOM ETISH',
                        style: AppText.ui(11, color: p.blue, weight: FontWeight.w600)
                            .copyWith(letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text('${info.nameUz} · $ayah-oyat',
                        style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: p.blue),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  final SurahInfo info;
  final int read;
  final VoidCallback? onTap;
  const _SurahTile({required this.info, required this.read, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final pct = info.ayahCount == 0 ? 0.0 : (read / info.ayahCount).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Material(
          color: p.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: p.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  AyahNumber(info.id, size: 38),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.nameUz,
                            style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
                        Text(
                          '${info.ayahCount} oyat${info.revelation.isEmpty ? '' : ' · ${info.revelation}'}'
                          '${onTap == null ? ' · tez orada' : ''}',
                          style: AppText.ui(13, color: p.dim),
                        ),
                        if (pct > 0) ...[
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 3,
                              color: p.blue,
                              backgroundColor: p.line,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(info.nameAr,
                      textDirection: TextDirection.rtl,
                      style: AppText.arabic(22, color: p.glowText).copyWith(height: 1.4)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahHit extends StatelessWidget {
  final Surah surah;
  final Ayah ayah;
  final VoidCallback onTap;
  const _AyahHit({required this.surah, required this.ayah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${surah.nameUz} ${surah.id}:${ayah.n}',
                    style: AppText.ui(13, color: p.blue, weight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(ayah.translation,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.ui(15, color: p.ink).copyWith(height: 1.45)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sura tanlash oynasi (pastdan chiqadi). Tanlangan sura raqamini qaytaradi.
Future<int?> showSurahPicker(BuildContext context) async {
  final list = await QuranRepository.instance.index();
  if (!context.mounted) return null;
  final p = Pal.of(context);
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: p.bg,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SizedBox(
      height: MediaQuery.sizeOf(ctx).height * .75,
      child: ListView.builder(
        itemCount: list.length,
        itemBuilder: (ctx, i) {
          final s = list[i];
          return ListTile(
            enabled: s.available,
            leading: AyahNumber(s.id, size: 34),
            title: Text(s.nameUz, style: AppText.ui(16, color: p.ink)),
            subtitle: Text('${s.ayahCount} oyat', style: AppText.ui(13, color: p.dim)),
            trailing: Text(s.nameAr,
                textDirection: TextDirection.rtl,
                style: AppText.arabic(20, color: p.glowText).copyWith(height: 1.3)),
            onTap: () => Navigator.of(ctx).pop(s.id),
          );
        },
      ),
    ),
  );
}
