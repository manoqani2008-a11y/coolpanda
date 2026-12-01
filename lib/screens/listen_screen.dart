import 'package:flutter/material.dart';

import '../audio/audio.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../visuals/wave_band.dart';
import '../widgets/common.dart';
import 'quran_list_screen.dart';

/// "Tinglash": oyatma-oyat qiroat, ma'nosi bilan birga.
class ListenScreen extends StatefulWidget {
  final bool active;
  const ListenScreen({super.key, required this.active});

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen> {
  int? _surahId;
  int _ayah = 1;

  void _play(AppState st, Surah s, int ayah) {
    setState(() => _ayah = ayah);
    AudioService.instance.playAyah(st.reciter, s.id, ayah, onDone: () {
      if (!mounted) return;
      if (ayah < s.ayahs.length) _play(st, s, ayah + 1);
    });
  }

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
          return ListView(
            padding: EdgeInsets.fromLTRB(wide ? 100 : 20, 20, 20, 32),
            children: [
              const PageHeader(
                eyebrow: 'TINGLASH',
                title: 'Qiroat',
                subtitle: "Oyatma-oyat tinglang va ma'nosini kuzatib boring.",
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final v = await showSurahPicker(context);
                      if (v != null) {
                        AudioService.instance.stop();
                        setState(() {
                          _surahId = v;
                          _ayah = 1;
                        });
                      }
                    },
                    icon: const Icon(Icons.expand_more),
                    label: Text(s == null ? '…' : '${s.id}. ${s.nameUz}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      side: BorderSide(color: p.line),
                      foregroundColor: p.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(st.reciter.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.ui(14, color: p.dim)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (s == null)
                SizedBox(height: 300, child: Loading(error: snap.error))
              else
                _Player(surah: s, ayah: _ayah.clamp(1, s.ayahs.length), onPlay: (a) => _play(st, s, a)),
            ],
          );
        },
      ),
    );
  }
}

class _Player extends StatelessWidget {
  final Surah surah;
  final int ayah;
  final ValueChanged<int> onPlay;
  const _Player({required this.surah, required this.ayah, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final a = surah.ayahs[ayah - 1];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: p.line),
      ),
      child: ValueListenableBuilder(
        valueListenable: AudioService.instance.nowPlaying,
        builder: (context, playing, _) {
          final isPlaying = playing != null && playing.$1 == surah.id;
          return Column(
            children: [
              const SizedBox(height: 20),
              Text(surah.nameAr,
                  textDirection: TextDirection.rtl,
                  style: AppText.arabic(22, color: p.ink).copyWith(height: 1.3)),
              Text('${surah.nameUz.toUpperCase()} · $ayah / ${surah.ayahs.length}',
                  style: AppText.ui(11, color: p.dim, weight: FontWeight.w600)
                      .copyWith(letterSpacing: 2)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    key: ValueKey(ayah),
                    children: [
                      Text(a.arabic,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: AppText.arabic(30, color: p.glowText)),
                      const SizedBox(height: 6),
                      Text(a.translation,
                          textAlign: TextAlign.center,
                          style: AppText.ui(15, color: p.dim).copyWith(height: 1.5)),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 120,
                child: WaveBand(seed: ayah * 17, active: isPlaying, light: p.light),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Oldingi oyat',
                      onPressed: ayah > 1 ? () => onPlay(ayah - 1) : null,
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      tooltip: isPlaying ? "To'xtatish" : 'Tinglash',
                      onPressed: () => isPlaying ? AudioService.instance.stop() : onPlay(ayah),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(60, 60),
                        backgroundColor: const Color(0xFF2E74DC),
                        foregroundColor: Colors.white,
                      ),
                      icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 32),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: 'Keyingi oyat',
                      onPressed: ayah < surah.ayahs.length ? () => onPlay(ayah + 1) : null,
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
