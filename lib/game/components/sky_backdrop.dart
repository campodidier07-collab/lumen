import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/sky.dart';
import '../lumen_game.dart';

class SkyBackdrop extends Component with HasGameReference<LumenGame> {
  static const period = 32.0;

  double time = 0;
  final _stars = List<_FixedStar>.generate(36, _FixedStar.new);

  double get phase => (time / period) % 1;

  String get phaseName => skyPhaseName(phase);

  bool get isNight => skyIsNight(phase);

  @override
  void update(double dt) {
    time += dt;
  }

  @override
  void render(Canvas canvas) {
    final size = game.camera.viewport.size;
    if (size.x <= 0 || size.y <= 0) return;

    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final tint = skyTint(phase);
    canvas.drawRect(rect, Paint()..color = tint);

    final span = math.min(size.x, size.y);
    final breathA = 1 + math.sin(time * 0.3) * 0.08;
    final breathB = 1 + math.sin(time * 0.25 + 1) * 0.08;
    _nebula(canvas, Offset(size.x * 0.2, size.y * 0.25), span * 0.45 * breathA, const Color(0xFF6A589C));
    _nebula(canvas, Offset(size.x * 0.8, size.y * 0.7), span * 0.5 * breathB, const Color(0xFF4C7394));

    _aurora(canvas, size);

    final night = isNight ? 1.0 : 0.45;
    for (final star in _stars) {
      final alpha = night * (0.35 + 0.65 * (0.5 + 0.5 * math.sin(time * 1.6 + star.seed)));
      final paint = Paint()..color = const Color(0xFFF7F1E6).withValues(alpha: alpha.clamp(0.05, 1));
      canvas.drawCircle(Offset(star.nx * size.x, star.ny * size.y), star.radius, paint);
    }

    _shootingStar(canvas, size);
  }

  void _nebula(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.33), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _aurora(Canvas canvas, Vector2 size) {
    if (!isNight) return;
    final breath = 0.5 + 0.5 * math.sin(time * 0.15);
    const baseColors = <Color>[Color(0xFF30D48A), Color(0xFF7B6AEE), Color(0xFF40C8B0)];
    for (var band = 0; band < 3; band++) {
      final baseY = size.y * (0.08 + band * 0.06);
      final path = Path()..moveTo(-10, baseY + 40);
      for (var x = -10.0; x <= size.x + 10; x += 24) {
        final wave = math.sin(x * 0.006 + time * 0.22 + band * 1.5) * 22
                   + math.sin(x * 0.012 + time * 0.38 + band * 0.8) * 10;
        path.lineTo(x, baseY + wave);
      }
      path.lineTo(size.x + 10, baseY + 40);
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = baseColors[band].withValues(alpha: 0.04 * breath + 0.02),
      );
    }
  }

  void _shootingStar(Canvas canvas, Vector2 size) {
    final cycle = (time * 0.28) % 16;
    if (cycle > 2.0) return;
    final p = cycle / 2.0;
    final sx = size.x * (-0.08 + p * 1.12);
    final sy = size.y * (0.04 + p * 0.16);
    for (var i = 0; i < 7; i++) {
      final t = i / 7;
      canvas.drawCircle(
        Offset(sx - t * 32, sy - t * 9),
        2.4 - t * 1.8,
        Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: (1 - t) * 0.55 * (1 - p * 0.4)),
      );
    }
    canvas.drawCircle(Offset(sx, sy), 3, Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: 1 - p * 0.3));
  }
}

class _FixedStar {
  _FixedStar(int index)
      : nx = _random(index, 1),
        ny = _random(index, 2),
        radius = index.isEven ? 1.1 : 1.7,
        seed = index * 0.7;

  final double nx;
  final double ny;
  final double radius;
  final double seed;

  static double _random(int index, int salt) {
    final value = math.sin(index * 12.9898 + salt * 78.233) * 43758.5453;
    return value - value.floorToDouble();
  }
}

class RainVeil extends Component with HasGameReference<LumenGame> {
  final _drops = List<_Drop>.generate(32, _Drop.new);

  @override
  void update(double dt) {
    final height = game.camera.viewport.size.y;
    if (height <= 0) return;
    for (final drop in _drops) {
      drop.y += dt * drop.speed;
      if (drop.y > height + 20) drop.y = -20;
    }
  }

  @override
  void render(Canvas canvas) {
    final size = game.camera.viewport.size;
    final paint = Paint()
      ..color = const Color(0x99E4F0FA)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final drop in _drops) {
      final x = drop.nx * size.x;
      canvas.drawLine(Offset(x, drop.y), Offset(x - 5, drop.y + 16), paint);
    }
  }
}

class _Drop {
  _Drop(int index)
      : nx = (index * 0.173) % 1,
        y = (index * 37) % 800,
        speed = 220 + (index % 5) * 40;

  final double nx;
  double y;
  final double speed;
}
