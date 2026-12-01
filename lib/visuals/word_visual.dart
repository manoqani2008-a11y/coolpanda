import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Animatsiya shablonlari. Har bir so'z JSON'dagi "visual" maydoni orqali
/// shulardan biriga bog'lanadi. Yangi shablon qo'shish: shu ro'yxatga nom,
/// [WordVisualPainter.paint] ichiga chizish funksiyasi va docs/DATA.md ga tavsif.
const visualTemplates = ['waves', 'burst', 'rings', 'orbits', 'path', 'scatter'];

/// So'z manzarasi: doimiy aylanib turadigan animatsiya.
class WordVisual extends StatefulWidget {
  final String type;
  final List<String> keys;
  const WordVisual({super.key, required this.type, this.keys = const []});

  @override
  State<WordVisual> createState() => _WordVisualState();
}

class _WordVisualState extends State<WordVisual>
    with SingleTickerProviderStateMixin {
  static const _period = 600.0; // soniya; t shu oraliqda o'sib boradi
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.infinite,
          painter: WordVisualPainter(
            type: widget.type,
            t: reduce ? 4 : _c.value * _period,
            keys: widget.keys,
          ),
        ),
      ),
    );
  }
}

class WordVisualPainter extends CustomPainter {
  final String type;
  final double t;
  final List<String> keys;

  WordVisualPainter({required this.type, required this.t, this.keys = const []});

  static double _rnd(num i) {
    final x = math.sin(i * 127.1 + 311.7) * 43758.5;
    return x - x.floorToDouble();
  }

  static void _glow(Canvas c, Offset o, double r, Color col) {
    final p = Paint()
      ..shader = ui.Gradient.radial(o, r, [col, col.withValues(alpha: 0)]);
    c.drawCircle(o, r, p);
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    if (w <= 0 || h <= 0) return;
    _stars(c, w, h);
    switch (type) {
      case 'waves':
        _waves(c, w, h);
      case 'burst':
        _burst(c, w, h);
      case 'rings':
        _rings(c, w, h);
      case 'orbits':
        _orbits(c, w, h);
      case 'path':
        _path(c, w, h);
      case 'scatter':
        _scatter(c, w, h);
      default:
        _waves(c, w, h);
    }
    if (keys.length >= 2) _keys(c, w, h);
  }

  void _stars(Canvas c, double w, double h) {
    final p = Paint();
    for (var i = 0; i < 60; i++) {
      final a = 0.15 + 0.35 * (math.sin(t * .6 + i)).abs() * _rnd(i);
      p.color = Color.fromRGBO(200, 220, 255, a);
      c.drawRect(Rect.fromLTWH(_rnd(i + 1) * w, _rnd(i + 7) * h * .7, 1.3, 1.3), p);
    }
  }

  void _waves(Canvas c, double w, double h) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var k = 0; k < 26; k++) {
      final base = h * .55 + k * (h * .42 / 26);
      final path = Path();
      for (double x = 0; x <= w; x += 6) {
        final u = x / w;
        final d = u - .5 - .15 * math.sin(t * .3);
        final bump = math.exp(-(d * d) / .03) * h * .16;
        final y = base -
            bump * (1 - k / 30) +
            math.sin(u * 9 + t * 1.2 + k * .3) * 6 +
            math.sin(u * 3 - t * .7) * 10;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      p.color = Color.fromRGBO(110 + k * 3, 170 + k * 2, 255, .15 + .5 * (1 - k / 26));
      c.drawPath(path, p);
    }
  }

  void _burst(Canvas c, double w, double h) {
    final cx = w * .7, cy = h * .62, m = math.min(w, h);
    _glow(c, Offset(cx, cy), m * .5, const Color.fromRGBO(255, 180, 100, .25));
    final p = Paint();
    for (var i = 0; i < 420; i++) {
      final a = _rnd(i) * math.pi * 2 + t * .05;
      final r = (.08 + _rnd(i + 3) * .9) * m * .55 * (1 + .04 * math.sin(t * 2 + i));
      p.color = Color.fromRGBO(255, 170 + (_rnd(i + 5) * 70).floor(), 110,
          .25 + .6 * (math.sin(t * 1.5 + i * .7)).abs());
      c.drawCircle(Offset(cx + math.cos(a) * r, cy + math.sin(a) * r * .8),
          1 + _rnd(i + 9) * 1.6, p);
    }
    _glow(c, Offset(cx, cy), 26, const Color.fromRGBO(255, 235, 200, .95));
  }

  void _rings(Canvas c, double w, double h) {
    final cx = w * .5, cy = h * 1.02, mx = math.max(w, h);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (var k = 1; k < 34; k++) {
      final rr = k * mx * .022;
      final path = Path();
      for (double a = 0; a <= math.pi * 2 + .1; a += .05) {
        final r = rr + math.sin(a * 5 + k) * k * .5 + math.sin(t * .8 + k * .4) * 2;
        final o = Offset(cx + math.cos(a) * r, cy + math.sin(a) * r * .9);
        a == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      p.color = Color.fromRGBO(
          90, 170 + k * 2, 255, .15 + .55 * (math.sin(k * .6 - t * .9)).abs());
      c.drawPath(path, p);
    }
  }

  void _orbits(Canvas c, double w, double h) {
    final cx = w * .6, cy = h * .62;
    _glow(c, Offset(cx, cy), 90, const Color.fromRGBO(140, 200, 255, .45));
    _glow(c, Offset(cx, cy), 14, Colors.white);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color.fromRGBO(150, 200, 255, .35);
    for (var k = 1; k < 6; k++) {
      final rx = k * math.min(w, h * 1.6) * .13, ry = rx * .38;
      c.save();
      c.translate(cx, cy);
      c.rotate(-.15);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2), ring);
      final a = t * (.9 / k) + k * 1.7;
      _glow(c, Offset(math.cos(a) * rx, math.sin(a) * ry), 10,
          const Color.fromRGBO(200, 230, 255, .9));
      c.restore();
    }
  }

  void _path(Canvas c, double w, double h) {
    final vx = w * .5, vy = h * .42;
    _glow(c, Offset(vx, vy), math.min(w, h) * .45, const Color.fromRGBO(120, 190, 255, .35));
    _glow(c, Offset(vx, vy), 10, Colors.white);
    final rail = Paint()
      ..strokeWidth = 1
      ..color = const Color.fromRGBO(120, 180, 255, .5);
    for (var i = -6; i <= 6; i++) {
      c.drawLine(Offset(vx, vy), Offset(vx + i * w * .14, h), rail);
    }
    final dash = Paint();
    for (var j = 0; j < 14; j++) {
      final p = ((j / 14) + t * .12) % 1;
      final y = vy + (h - vy) * p * p, half = w * .84 * p * p * .5;
      dash
        ..color = Color.fromRGBO(255, 200, 130, p * .9)
        ..strokeWidth = .5 + p * 3;
      c.drawLine(Offset(vx - half, y), Offset(vx + half, y), dash);
    }
  }

  void _scatter(Canvas c, double w, double h) {
    final p = Paint();
    for (var i = 0; i < 220; i++) {
      var x = (_rnd(i) * w +
              math.sin(t * .4 + i) * 40 * _rnd(i + 2) +
              t * 12 * (_rnd(i + 4) - .5)) %
          w;
      if (x < 0) x += w;
      final y = h * .35 + _rnd(i + 6) * h * .6 + math.cos(t * .5 + i * 1.3) * 20;
      p.color = Color.fromRGBO(150 + (_rnd(i + 8) * 60).floor(), 140, 220,
          .15 + .5 * (math.sin(t * .7 + i)).abs());
      c.drawCircle(Offset(x, y), 1 + _rnd(i + 1) * 2, p);
    }
  }

  void _keys(Canvas c, double w, double h) {
    const pts = [
      (.3, .72, Color.fromRGBO(200, 150, 255, .9)),
      (.82, .48, Color.fromRGBO(110, 190, 255, .95)),
    ];
    for (var i = 0; i < 2; i++) {
      final (px, py, col) = pts[i];
      final o = Offset(w * px, h * py + math.sin(t + i) * 4);
      _glow(c, o, 26, col);
      _glow(c, o, 5, Colors.white);
      final tp = TextPainter(
        text: TextSpan(
          text: keys[i],
          style: const TextStyle(
              color: Color(0xFFCFE0FF), fontSize: 11, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final right = o.dx > w * .6;
      tp.paint(c, Offset(right ? o.dx - 22 - tp.width : o.dx + 22, o.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(WordVisualPainter old) =>
      old.t != t || old.type != type || old.keys != keys;
}
