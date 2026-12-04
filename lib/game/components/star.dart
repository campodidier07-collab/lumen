import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'spark.dart';
import '../lumen_game.dart';

class GlowStar extends PositionComponent with CollisionCallbacks, HasGameReference<LumenGame> {
  GlowStar({required this.starId, required Vector2 position})
      : super(position: position, size: Vector2.all(28), anchor: Anchor.center);

  final String starId;
  double _time = 0;
  final Vector2 _origin = Vector2.zero();
  bool taken = false;

  @override
  Future<void> onLoad() async {
    _origin.setFrom(position);
    add(CircleHitbox(radius: 16));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (!game.journey.data.reducedMotion) {
      position.y = _origin.y + math.sin(_time * 2) * 6;
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    final pulse = 8 + math.sin(_time * 3) * 1.2;
    drawSpark(canvas, center, pulse, const Color(0xFFF6E29A));
  }
}
