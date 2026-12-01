import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';
import '../visuals/word_visual.dart';
import '../widgets/common.dart';

/// Oyatni so'zma-so'z ko'rsatadigan ekran.
/// wordIndex == words.length bo'lsa — "Butun oyat" xulosasi ko'rsatiladi.
class AyahScreen extends StatefulWidget {
  final Surah surah;
  final int ayahIndex;
  const AyahScreen({super.key, required this.surah, required this.ayahIndex});

  @override
  State<AyahScreen> createState() => _AyahScreenState();
}

class _AyahScreenState extends State<AyahScreen> {
  late int _a = widget.ayahIndex;
  int _w = 0;

  Ayah get _ayah => widget.surah.ayahs[_a];
  bool get _summary => _w >= _ayah.words.length;
  bool get _isFirst => _a == 0 && _w == 0;
  bool get _isLast => _summary && _a == widget.surah.ayahs.length - 1;

  void _next() => setState(() {
        if (_w < _ayah.words.length) {
          _w++;
        } else if (_a < widget.surah.ayahs.length - 1) {
          _a++;
          _w = 0;
        }
      });

  void _prev() => setState(() {
        if (_w > 0) {
          _w--;
        } else if (_a > 0) {
          _a--;
          _w = widget.surah.ayahs[_a].words.length;
        }
      });

  @override
  Widget build(BuildContext context) {
    final n = _ayah.words.length;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.surah.nameUz} ${widget.surah.id}:${_ayah.n}',
            style: AppText.ui(16, weight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(_summary ? 'Butun oyat' : "So'z ${_w + 1} / $n",
                  style: AppText.ui(14, color: AppColors.dim)),
            ),
          ),
        ],
      ),
      body: NightBackground(
        child: GestureDetector(
          // Arabcha o'ngdan chapga o'qiladi: o'ngga surish — keyingi so'z.
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v > 300 && !_isLast) _next();
            if (v < -300 && !_isFirst) _prev();
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _WordRow(
                ayah: _ayah,
                active: _summary ? null : _w,
                onTap: (i) => setState(() => _w = i),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: _summary
                    ? _Summary(key: ValueKey('s$_a'), surah: widget.surah, ayah: _ayah)
                    : _WordDetail(key: ValueKey('w$_a-$_w'), word: _ayah.words[_w]),
              ),
            ],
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
                  side: const BorderSide(color: AppColors.line),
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
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 14,
          runSpacing: 4,
          children: [
            for (var i = 0; i < ayah.words.length; i++)
              _WordChip(
                word: ayah.words[i],
                on: active == null || active == i,
                onTap: () => onTap(i),
              ),
            AyahNumber(ayah.n, size: 34),
          ],
        ),
      );
}

class _WordChip extends StatelessWidget {
  final Word word;
  final bool on;
  final VoidCallback onTap;
  const _WordChip({required this.word, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: word.meaning,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 250),
            opacity: on ? 1 : .5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      word.ar,
                      textAlign: TextAlign.center,
                      style: AppText.arabic(36, color: on ? AppColors.glowText : AppColors.ink)
                          .copyWith(shadows: on
                              ? const [Shadow(color: Color(0xCC5FB0FF), blurRadius: 22)]
                              : null),
                    ),
                    Container(
                      padding: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: on ? AppColors.blue : AppColors.dim, width: 1.5),
                        ),
                      ),
                      child: Text(
                        '${word.position}',
                        textAlign: TextAlign.center,
                        style: AppText.ui(12, color: on ? AppColors.blue : AppColors.dim),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _WordDetail extends StatelessWidget {
  final Word word;
  const _WordDetail({super.key, required this.word});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.line),
                gradient: const RadialGradient(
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
                        Text(word.meaning,
                            style: AppText.serif(36).copyWith(
                                shadows: const [Shadow(color: Colors.black54, blurRadius: 24)])),
                        const SizedBox(height: 6),
                        Text(word.translit, style: AppText.ui(15, color: AppColors.dim)),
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
                    style: AppText.arabic(30, color: AppColors.gold)
                        .copyWith(letterSpacing: 6, height: 1.4)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          InfoBox(
            title: "Ma'nosi",
            child: Text(word.note, style: AppText.ui(17).copyWith(height: 1.5)),
          ),
        ],
      );
}

class _Summary extends StatelessWidget {
  final Surah surah;
  final Ayah ayah;
  const _Summary({super.key, required this.surah, required this.ayah});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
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
                          Text(w.ar, style: AppText.arabic(34, color: AppColors.glowText)),
                          Text(w.meaning,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.ltr,
                              style: AppText.ui(14, color: AppColors.blue, weight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(ayah.translation,
                textAlign: TextAlign.center,
                style: AppText.serif(24, italic: true).copyWith(height: 1.35)),
            const SizedBox(height: 8),
            Text('${surah.nameUz} ${surah.id}:${ayah.n}',
                style: AppText.ui(14, color: AppColors.dim)),
          ],
        ),
      );
}
