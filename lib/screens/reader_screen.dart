import 'package:flutter/material.dart';

import '../audio/audio.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../visuals/wave_band.dart';
import '../widgets/common.dart';
import 'ayah_screen.dart';
import 'shell.dart';

/// Asosiy o'qish ekrani: oyat so'zlari, so'z tanlash, ma'no kartasi va pastda jonli to'lqin.
class ReaderScreen extends StatefulWidget {
  final bool active;
  const ReaderScreen({super.key, required this.active});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  Surah? _surah;
  Object? _error;
  int? _word; // tanlangan so'z indeksi
  int _loadedFor = 0;

  Future<void> _load(int id) async {
    _loadedFor = id;
    try {
      final s = await QuranRepository.instance.surah(id);
      if (!mounted || _loadedFor != id) return;
      setState(() {
        _surah = s;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final st = AppScope.of(context);
    if (st.surah != _loadedFor) {
      _word = null;
      _load(st.surah);
    }
  }

  void _goAyah(AppState st, int delta) async {
    final s = _surah;
    if (s == null) return;
    var a = st.ayah + delta;
    if (a < 1) {
      if (s.id == 1) return;
      final prev = await QuranRepository.instance.surah(s.id - 1);
      st.setPosition(prev.id, prev.ayahs.length);
    } else if (a > s.ayahs.length) {
      if (s.id == 114) return;
      st.setPosition(s.id + 1, 1);
    } else {
      st.setPosition(s.id, a);
    }
    setState(() => _word = null);
    AudioService.instance.sfx(Sfx.ayahEnd, enabled: st.sfx);
  }

  void _pick(AppState st, int i) {
    setState(() => _word = _word == i ? null : i);
    AudioService.instance.sfx(Sfx.open, enabled: st.sfx);
  }

  void _togglePlay(AppState st) {
    final a = AudioService.instance;
    if (a.nowPlaying.value != null) {
      a.stop();
      return;
    }
    void playFrom(int s, int ay) {
      a.playAyah(st.reciter, s, ay, onDone: () {
        final cur = _surah;
        if (!mounted || cur == null) return;
        if (ay < cur.ayahs.length) {
          st.setPosition(s, ay + 1);
          setState(() => _word = null);
          playFrom(s, ay + 1);
        }
      });
    }

    playFrom(st.surah, st.ayah);
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = Pal.of(context);
    final s = _surah;
    if (s == null || s.id != st.surah) return Loading(error: _error);
    final ayIndex = (st.ayah - 1).clamp(0, s.ayahs.length - 1);
    final ayah = s.ayahs[ayIndex];
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final arSize = (wide ? 52.0 : 36.0) * st.fontScale;

    return SafeArea(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v > 300) _goAyah(st, 1); // arabcha: o'ngga surish — keyingi
          if (v < -300) _goAyah(st, -1);
        },
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: wide ? 190 : 150,
              child: ValueListenableBuilder(
                valueListenable: AudioService.instance.nowPlaying,
                builder: (_, playing, __) => WaveBand(
                  seed: ayah.n * 31 + (_word ?? 0),
                  active: _word != null || playing != null,
                  light: p.light,
                ),
              ),
            ),
            Column(
              children: [
                _TopBar(surah: s, ayah: ayah.n, wide: wide),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(wide ? 96 : 16, 8, wide ? 48 : 16, 24),
                    child: Column(
                      children: [
                        if (ayah.n == 1 && s.showBasmala)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(basmala,
                                textDirection: TextDirection.rtl,
                                style: AppText.arabic(arSize * .6, color: p.dim)),
                          ),
                        SizedBox(height: wide ? 40 : 12),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: arSize * .28,
                            runSpacing: 4,
                            children: [
                              for (var i = 0; i < ayah.words.length; i++)
                                _WordButton(
                                  text: ayah.words[i].ar,
                                  size: arSize,
                                  selected: _word == i,
                                  onTap: () => _pick(st, i),
                                ),
                              AyahNumber(ayah.n, size: arSize * .8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          switchInCurve: Curves.easeOut,
                          transitionBuilder: (c, a) => FadeTransition(
                            opacity: a,
                            child: SlideTransition(
                              position: Tween(begin: const Offset(0, .06), end: Offset.zero)
                                  .animate(a),
                              child: c,
                            ),
                          ),
                          child: _word == null
                              ? _AyahTranslation(
                                  key: ValueKey('t${s.id}:${ayah.n}'), ayah: ayah)
                              : _MeaningCard(
                                  key: ValueKey('m${s.id}:${ayah.n}:$_word'),
                                  surah: s,
                                  ayahIndex: ayIndex,
                                  word: ayah.words[_word!],
                                  wordIndex: _word!,
                                  translation: ayah.translation,
                                ),
                        ),
                        SizedBox(height: wide ? 180 : 140),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: wide ? 40 : 18),
                  child: _Controls(
                    saved: st.isSaved(s.id, ayah.n),
                    onPrev: () => _goAyah(st, -1),
                    onNext: () => _goAyah(st, 1),
                    onPlay: () => _togglePlay(st),
                    onSmaller: () => st.setFontScale((st.fontScale - .1).clamp(.7, 1.8)),
                    onBigger: () => st.setFontScale((st.fontScale + .1).clamp(.7, 1.8)),
                    onSave: () {
                      st.toggleBookmark(s.id, ayah.n);
                      AudioService.instance.sfx(Sfx.ping, enabled: st.sfx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final Surah surah;
  final int ayah;
  final bool wide;
  const _TopBar({required this.surah, required this.ayah, required this.wide});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final st = AppScope.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(wide ? 96 : 12, 10, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: "Suralar ro'yxati",
            onPressed: () => Shell.go(context, 1),
            icon: Icon(Icons.menu_book_outlined, color: p.ink),
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              side: BorderSide(color: p.line),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(surah.nameAr,
                    textDirection: TextDirection.rtl,
                    style: AppText.arabic(26, color: p.ink).copyWith(height: 1.4)),
                Text('${surah.nameUz.toUpperCase()} · $ayah / ${surah.ayahs.length}',
                    style: AppText.ui(11, color: p.dim, weight: FontWeight.w600)
                        .copyWith(letterSpacing: 2)),
              ],
            ),
          ),
          IconButton(
            tooltip: p.light ? 'Tungi rejim' : 'Kunduzgi rejim',
            onPressed: () => st.setLight(!p.light),
            icon: Icon(p.light ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                color: p.ink),
            style: IconButton.styleFrom(
              minimumSize: const Size(44, 44),
              side: BorderSide(color: p.line),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordButton extends StatelessWidget {
  final String text;
  final double size;
  final bool selected;
  final VoidCallback onTap;
  const _WordButton(
      {required this.text, required this.size, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected ? p.blue.withValues(alpha: p.light ? .10 : .12) : Colors.transparent,
            boxShadow: selected && !p.light
                ? [BoxShadow(color: p.blue.withValues(alpha: .35), blurRadius: 28)]
                : null,
          ),
          child: Text(
            text,
            style: AppText.arabic(size, color: selected ? p.glowText : p.ink).copyWith(
              shadows: selected && !p.light
                  ? [Shadow(color: p.blue.withValues(alpha: .9), blurRadius: 18)]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahTranslation extends StatelessWidget {
  final Ayah ayah;
  const _AyahTranslation({super.key, required this.ayah});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        children: [
          Text(ayah.translation,
              textAlign: TextAlign.center,
              style: AppText.serif(18, color: p.ink.withValues(alpha: .85), italic: true)
                  .copyWith(height: 1.5)),
          const SizedBox(height: 14),
          Text("SO'Z MA'NOSI UCHUN SO'ZGA BOSING",
              style: AppText.ui(11, color: p.dim, weight: FontWeight.w600)
                  .copyWith(letterSpacing: 2.5)),
        ],
      ),
    );
  }
}

class _MeaningCard extends StatelessWidget {
  final Surah surah;
  final int ayahIndex;
  final Word word;
  final int wordIndex;
  final String translation;
  const _MeaningCard({
    super.key,
    required this.surah,
    required this.ayahIndex,
    required this.word,
    required this.wordIndex,
    required this.translation,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
        decoration: BoxDecoration(
          color: p.card.withValues(alpha: p.light ? 1 : .82),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.blue.withValues(alpha: .35)),
          boxShadow: [
            BoxShadow(color: p.blue.withValues(alpha: p.light ? .10 : .18), blurRadius: 40),
          ],
        ),
        child: Column(
          children: [
            Text(word.ar,
                textDirection: TextDirection.rtl,
                style: AppText.arabic(34, color: p.blue).copyWith(height: 1.5)),
            Text(
              word.hasMeaning ? word.meaning : "Lug'atga hali qo'shilmagan",
              textAlign: TextAlign.center,
              style: word.hasMeaning
                  ? AppText.serif(24, color: p.ink)
                  : AppText.ui(15, color: p.dim),
            ),
            if (word.translit.isNotEmpty)
              Text(word.translit, style: AppText.ui(14, color: p.dim)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: p.line, height: 1),
            ),
            Text(translation,
                textAlign: TextAlign.center,
                style: AppText.ui(15, color: p.dim).copyWith(height: 1.5)),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => AyahScreen(
                    surah: surah, ayahIndex: ayahIndex, wordIndex: wordIndex),
              )),
              child: const Text("Batafsil: so'zma-so'z →"),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  final bool saved;
  final VoidCallback onPrev, onNext, onPlay, onSmaller, onBigger, onSave;
  const _Controls({
    required this.saved,
    required this.onPrev,
    required this.onNext,
    required this.onPlay,
    required this.onSmaller,
    required this.onBigger,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    Widget b(IconData i, String tip, VoidCallback f, {Color? color}) => IconButton(
          tooltip: tip,
          onPressed: f,
          icon: Icon(i, color: color ?? p.ink.withValues(alpha: .8)),
          style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: p.card.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          b(Icons.chevron_left, 'Oldingi oyat', onPrev),
          b(Icons.remove, 'Kichikroq matn', onSmaller),
          ValueListenableBuilder(
            valueListenable: AudioService.instance.nowPlaying,
            builder: (_, playing, __) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: IconButton.filled(
                tooltip: playing == null ? 'Qiroatni tinglash' : "To'xtatish",
                onPressed: onPlay,
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  backgroundColor: const Color(0xFF2E74DC),
                  foregroundColor: Colors.white,
                ),
                icon: Icon(playing == null ? Icons.play_arrow_rounded : Icons.pause_rounded),
              ),
            ),
          ),
          b(Icons.add, 'Kattaroq matn', onBigger),
          b(saved ? Icons.bookmark : Icons.bookmark_border, 'Saqlash', onSave,
              color: saved ? p.gold : null),
          b(Icons.chevron_right, 'Keyingi oyat', onNext),
        ],
      ),
    );
  }
}
