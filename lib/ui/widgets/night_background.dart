import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fondo del menú, la colección y los ajustes. El cielo del viaje vive en Flame.
class NightBackground extends StatefulWidget {
  const NightBackground({super.key, this.child});

  final Widget? child;

  @override
  State<NightBackground> createState() => _NightBackgroundState();
}

class _NightBackgroundState extends State<NightBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
      return CustomPaint(
        painter: _NightSkyPainter(_controller.value),
        child: SizedBox.expand(child: child),
      );
      },
      child: widget.child,
    );
  }
}

class _NightSkyPainter extends CustomPainter {
  _NightSkyPainter(this.turn);

  final double turn;
  static final List<Offset> _stars = List<Offset>.generate(48, (i) {
    final random = math.Random(i * 19 + 3);
    return Offset(random.nextDouble(), random.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1633), Color(0xFF241833), Color(0xFF12101F)],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    _nebula(canvas, Offset(size.width * 0.22, size.height * 0.3), size.shortestSide * 0.42, const Color(0xFF6E5AA8));
    _nebula(canvas, Offset(size.width * 0.78, size.height * 0.62), size.shortestSide * 0.5, const Color(0xFF4E6F96));
    _nebula(canvas, Offset(size.width * 0.5, size.height * 0.78), size.shortestSide * 0.36, const Color(0xFF8A5C78));

    final t = turn * math.pi * 2;
    for (var i = 0; i < _stars.length; i++) {
      final star = _stars[i];
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 1.4 + i));
      final paint = Paint()..color = const Color(0xFFF7F1E6).withValues(alpha: 0.25 + 0.7 * twinkle);
      canvas.drawCircle(Offset(star.dx * size.width, star.dy * size.height), i.isEven ? 1.2 : 1.8, paint);
    }

    final comet = (turn * 24) % 11;
    if (comet < 1.6) {
      final p = comet / 1.6;
      final start = Offset(size.width * (-0.1 + p * 1.15), size.height * (0.08 + p * 0.22));
      final tail = start - const Offset(36, 10);
      canvas.drawLine(
        tail,
        start,
        Paint()
          ..color = const Color(0xCCFFF6D8)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(start, 2.4, Paint()..color = const Color(0xFFFFF6D8));
    }
  }

  void _nebula(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.38), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _NightSkyPainter oldDelegate) => oldDelegate.turn != turn;
}
