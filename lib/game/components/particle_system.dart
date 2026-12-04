import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../lumen_game.dart';

/// Rich particle burst with glow, gravity, and randomised motion.
/// Used for planet completion celebrations and major discoveries.
class ParticleBurst extends PositionComponent {
  ParticleBurst(
    Vector2 pos, {
    this.count = 18,
    this.baseColor = const Color(0xFFF6E29A),
    this.accentColor = const Color(0xFFFFF8E8),
    this.speed = 130,
    this.maxLife = 0.75,
    this.particleSize = 3.2,
    this.gravity = 60,
  }) : super(position: pos, anchor: Anchor.center, priority: 30);

  final int count;
  final Color baseColor;
  final Color accentColor;
  final double speed;
  final double maxLife;
  final double particleSize;
  final double gravity;

  final _px = <double>[];
  final _py = <double>[];
  final _vx = <double>[];
  final _vy = <double>[];
  final _life = <double>[];
  final _maxL = <double>[];
  final _size = <double>[];
  final _colors = <Color>[];
  static final _rng = math.Random();

  @override
  void onMount() {
    super.onMount();
    for (var i = 0; i < count; i++) {
      final angle = i / count * math.pi * 2 + (_rng.nextDouble() - 0.5) * 0.4;
      final spd = speed * (0.4 + _rng.nextDouble() * 0.8);
      _px.add(0);
      _py.add(0);
      _vx.add(math.cos(angle) * spd);
      _vy.add(math.sin(angle) * spd);
      final l = maxLife * (0.6 + _rng.nextDouble() * 0.6);
      _life.add(l);
      _maxL.add(l);
      _size.add(particleSize * (0.5 + _rng.nextDouble()));
      _colors.add(i.isEven ? baseColor : accentColor);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    var alive = false;
    for (var i = _life.length - 1; i >= 0; i--) {
      _life[i] -= dt;
      if (_life[i] <= 0) continue;
      alive = true;
      _vx[i] *= 0.96;
      _vy[i] *= 0.96;
      _vy[i] += gravity * dt;
      _px[i] += _vx[i] * dt;
      _py[i] += _vy[i] * dt;
    }
    if (!alive) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _life.length; i++) {
      if (_life[i] <= 0) continue;
      final t = (1 - _life[i] / _maxL[i]).clamp(0.0, 1.0);
      final a = (1 - t).clamp(0.0, 1.0);
      final r = _size[i] * (1 - t * 0.5);
      final color = _colors[i];
      // Outer glow
      canvas.drawCircle(
        Offset(_px[i], _py[i]),
        r * 2.4,
        Paint()..color = color.withValues(alpha: a * 0.12),
      );
      // Core
      canvas.drawCircle(
        Offset(_px[i], _py[i]),
        r,
        Paint()..color = color.withValues(alpha: a * 0.85),
      );
      // Hot center
      canvas.drawCircle(
        Offset(_px[i], _py[i]),
        r * 0.35,
        Paint()..color = const Color(0xFFFFFFF0).withValues(alpha: a * 0.6),
      );
    }
  }
}

/// Viewport-space flash overlay used for planet completion moments.
class ScreenFlash extends Component with HasGameReference<LumenGame> {
  ScreenFlash({this.color = const Color(0xFFFFF6D8), this.duration = 0.45});

  final Color color;
  final double duration;
  double _life = 0;

  @override
  void onMount() {
    super.onMount();
    _life = duration;
    priority = 100;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final t = (_life / duration).clamp(0.0, 1.0);
    final size = game.camera.viewport.size;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = color.withValues(alpha: t * 0.3),
    );
  }
}
