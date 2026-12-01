import 'package:flutter/material.dart';

import '../audio/audio.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../visuals/word_visual.dart';
import '../widgets/common.dart';

/// Oyatni so'zma-so'z, katta manzara bilan ko'rsatadigan ekran.
/// wordIndex == words.length bo'lsa — "Butun oyat" xulosasi ko'rsatiladi.
class AyahScreen extends StatefulWidget {
  final Surah surah;
  final int ayahIndex;
  final int wordIndex;
  const AyahScreen({super.key, required this.surah, required this.ayahIndex, this.wordIndex = 0});

  @override
  State<AyahScreen> createState() => _AyahScreenState();
}

class _AyahScreenState extends State<AyahScreen> {
  late int _a = widget.ayahIndex;
  late int _w = widget.wordIndex;

  Ayah get _ayah => widget.surah.ayahs[_a];
  bool get _summary => _w >= _ayah.words.length;
  bool get _isFirst => _a == 0 && _w == 0;
  bool get _isLast => _summary && _a == widget.surah.ayahs.length - 1;

  void _sound(String s) => AudioService.instance.sfx(s, enabled: AppScope.read(context).sfx);

  void _next() {
    setState(() {
      if (_w < _ayah.words.length) {
        _w++;
      } else if (_a < widget.surah.ayahs.length - 1) {
        _a++;
        _w = 0;
      }
    });
    _sound(_summary ? Sfx.done : Sfx.open);
  }

  void _prev() {
    setState(() {
      if (_w > 0) {
        _w--;
      } else if (_a > 0) {
        _a--;
        _w = widget.surah.ayahs[_a].words.length;
      }
    });
    _sound(Sfx.open);
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final n = _ayah.words.length;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.surah.nameUz} ${widget.surah.id}:${_ayah.n}',
            style: AppText.ui(16, color: p.ink, weight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(_summary ? 'Butun oyat' : "So'z ${_w + 1} / $n",
                  style: AppText.ui(14, color: p.dim)),
            ),
          ),
        ],
      ),
      body: NightBackground(
        child: GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v > 300 && !_isLast) _next();
            if (v < -300 && !_isFirst) _prev();
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _WordRow(
                    ayah: _ayah,
                    active: _summary ? null : _w,
                    onTap: (i) {
                      setState(() => _w = i);
                      _sound(Sfx.open);
                    },
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: _summary
                        ? _Summary(key: ValueKey('s$_a'), surah: widget.surah, ayah: _ayah)
                        : _WordDetail(
                            key: ValueKey('w$_a-$_w'),
                            word: _ayah.words[_w],
                            ayahTranslation: _ayah.translation,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: _isFirst ? null : _prev,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  side: BorderSide(color: p.line),
                  foregroundColor: p.ink,
                ),
                child: const Text('← Oldingi'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _isLast ? null : _next,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  backgroundColor: const Color(0xFF2E74DC),
                  foregroundColor: Colors.white,
                ),
                child: Text(_summary
                    ? 'Keyingi oyat →'
                    : _w == n - 1
                        ? 'Butun oyat →'
                        : "Keyingi so'z →"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  final Ayah ayah;
  final int? active; // null = hammasi yonadi
  final ValueChanged<int> onTap;
  const _WordRow({required this.ayah, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          for (var i = 0; i < ayah.words.length; i++)
            InkWell(
              onTap: () => onTap(i),
              borderRadius: BorderRadius.circular(8),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: active == null || active == i ? 1 : .45,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          ayah.words[i].ar,
                          textAlign: TextAlign.center,
                          style: AppText.arabic(32,
                                  color: active == i ? p.glowText : p.ink)
                              .copyWith(
                            shadows: active == i && !p.light
                                ? [Shadow(color: p.blue.withValues(alpha: .8), blurRadius: 22)]
                                : null,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(top: 3),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                  color: active == i ? p.blue : p.dim, width: 1.5),
                            ),
                          ),
                          child: Text('${i + 1}',
                              textAlign: TextAlign.center,
                              style: AppText.ui(12, color: active == i ? p.blue : p.dim)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          AyahNumber(ayah.n, size: 32),
        ],
      ),
    );
  }
}

class _WordDetail extends StatelessWidget {
  final Word word;
  final String ayahTranslation;
  const _WordDetail({super.key, required this.word, required this.ayahTranslation});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 320,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 1),
                radius: 1.2,
                colors: [Color(0xFF14275A), Color(0xFF091231)],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                WordVisual(type: word.visual, keys: word.keys),
                Positioned(
                  left: 20,
                  top: 18,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        word.hasMeaning ? word.meaning : word.ar,
                        textDirection: word.hasMeaning ? TextDirection.ltr : TextDirection.rtl,
                        style: (word.hasMeaning
                                ? AppText.serif(34, color: const Color(0xFFE8EEFC))
                                : AppText.arabic(40, color: const Color(0xFFE8EEFC)))
                            .copyWith(shadows: const [Shadow(color: Colors.black54, blurRadius: 24)]),
                      ),
                      if (word.translit.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(word.translit,
                            style: AppText.ui(15, color: const Color(0xFF8D9BC4))),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (word.root != null) ...[
          InfoBox(
            title: "O'zak",
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(word.root!,
                  style: AppText.arabic(30, color: p.gold).copyWith(letterSpacing: 6, height: 1.4)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        InfoBox(
          title: word.note.isNotEmpty ? "Ma'nosi" : 'Oyat tarjimasi',
          child: Text(
            word.note.isNotEmpty
                ? word.note
                : (word.hasMeaning ? ayahTranslation : "Bu so'z lug'atga hali qo'shilmagan. $ayahTranslation"),
            style: AppText.ui(17, color: p.ink).copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  final Surah surah;
  final Ayah ayah;
  const _Summary({super.key, required this.surah, required this.ayah});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.line),
      ),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 12,
              children: [
                for (final w in ayah.words)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(w.ar, style: AppText.arabic(32, color: p.glowText)),
                        Text(w.hasMeaning ? w.meaning : '—',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.ltr,
                            style: AppText.ui(14, color: p.blue, weight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(ayah.translation,
              textAlign: TextAlign.center,
              style: AppText.serif(22, color: p.ink, italic: true).copyWith(height: 1.4)),
          const SizedBox(height: 8),
          Text('${surah.nameUz} ${surah.id}:${ayah.n}', style: AppText.ui(14, color: p.dim)),
        ],
      ),
    );
  }
}
