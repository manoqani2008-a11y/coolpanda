import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Ekran pastidagi jonli to'lqin: vertikal nur chiziqlari, chastota to'lqinlari va zarralar.
/// [seed] o'zgarganda (yangi so'z tanlanganda) shakl ravon o'zgaradi;
/// [active] — qiroat yoki tanlov paytida yorqinroq.
class WaveBand extends StatefulWidget {
  final int seed;
  final bool active;
  final bool light;
  const WaveBand({super.key, required this.seed, this.active = false, this.light = false});

  @override
  State<WaveBand> createState() => _WaveBandState();
}

class _WaveBandState extends State<WaveBand> with TickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 600));
  late final AnimationController _morph =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  int _from = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.seed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void didUpdateWidget(WaveBand old) {
    super.didUpdateWidget(old);
    if (old.seed != widget.seed) {
      _from = old.seed;
      _morph.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_clock, _morph]),
          builder: (_, __) => CustomPaint(
            size: Size.infinite,
            painter: _WavePainter(
              t: _clock.value * 600,
              from: _from,
              to: widget.seed,
              mix: Curves.easeInOut.transform(_morph.value),
              active: widget.active,
              light: widget.light,
            ),
          ),
        ),
      );
}

class _WavePainter extends CustomPainter {
  final double t, mix;
  final int from, to;
  final bool active, light;
  _WavePainter({
    required this.t,
    required this.from,
    required this.to,
    required this.mix,
    required this.active,
    required this.light,
  });

  static double _r(num i) {
    final x = math.sin(i * 127.1 + 311.7) * 43758.5;
    return x - x.floorToDouble();
  }

  double _shape(int seed, double u) {
    final a = 1 + _r(seed) * 3, b = 2 + _r(seed + 1) * 5, c = .25 + _r(seed + 2) * .5;
    return math.sin(u * a * math.pi + t * .9) * .5 +
        math.sin(u * b * math.pi - t * 1.3) * .3 +
        math.exp(-math.pow(u - c, 2) / .02) * .9;
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    if (w <= 0 || h <= 0) return;
    final base = light ? const Color(0xFF1F5FC9) : const Color(0xFF6CB8FF);
    final glow = active ? 1.0 : .7;

    // Pastdan ko'tarilgan yorug'lik
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, h), Offset.zero, [
          base.withValues(alpha: light ? .10 : .22 * glow),
          base.withValues(alpha: 0),
        ]),
    );

    // Vertikal nur chiziqlari
    final line = Paint()..strokeWidth = 1.2;
    final n = (w / 14).floor();
    for (var i = 0; i < n; i++) {
      final u = i / n;
      final amp = (_shape(from, u) * (1 - mix) + _shape(to, u) * mix).abs();
      final len = h * (.08 + .5 * amp * (.6 + .4 * math.sin(t * 2 + i)).abs()) * glow;
      final x = u * w + 7;
      line.shader = ui.Gradient.linear(Offset(x, h), Offset(x, h - len), [
        base.withValues(alpha: .55 * glow),
        base.withValues(alpha: 0),
      ]);
      c.drawLine(Offset(x, h), Offset(x, h - len), line);
    }

    // Chastota to'lqinlari
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 4; k++) {
      final path = Path();
      for (double x = 0; x <= w; x += 4) {
        final u = x / w;
        final sh = _shape(from, u) * (1 - mix) + _shape(to, u) * mix;
        final y = h * .72 - sh * h * (.14 - k * .025) * glow + math.sin(u * 12 + t * (1 + k * .3)) * 3;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      stroke
        ..strokeWidth = k == 0 ? 2.2 : 1
        ..color = (k == 0 ? base : const Color(0xFFB48CFF))
            .withValues(alpha: (k == 0 ? .9 : .35) * glow);
      if (k == 0) {
        c.drawPath(path, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = base.withValues(alpha: .18 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      c.drawPath(path, stroke);
    }

    // Zarralar
    final dot = Paint();
    for (var i = 0; i < 70; i++) {
      final x = (_r(i) * w + t * 8 * (_r(i + 3) - .5)) % w;
      final y = h * (.15 + _r(i + 5) * .8) + math.sin(t * .8 + i) * 6;
      dot.color = (i % 3 == 0 ? const Color(0xFFC896FF) : base)
          .withValues(alpha: (.15 + .5 * math.sin(t * 1.4 + i).abs()) * glow);
      c.drawCircle(Offset(x < 0 ? x + w : x, y), .8 + _r(i + 9) * 1.4, dot);
    }
  }

  @override
  bool shouldRepaint(_WavePainter o) =>
      o.t != t || o.mix != mix || o.to != to || o.active != active || o.light != light;
}
