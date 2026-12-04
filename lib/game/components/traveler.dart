import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'star.dart';
import '../lumen_game.dart';
import '../paint/cast.dart';

class Traveler extends PositionComponent with CollisionCallbacks, HasGameReference<LumenGame> {
  Traveler() : super(size: Vector2(64, 86), anchor: Anchor.center, priority: 20);

  final Vector2 velocity = Vector2.zero();
  Rect bounds = const Rect.fromLTRB(-430, -300, 430, 320);
  double speed = 170;
  double gait = 0;
  double time = 0;
  double facing = 1;
  double dash = 0;
  double dashCool = 0;
  double dashArm = 0;
  bool _stickHot = false;
  final List<Vector2> trail = [];

  void tryDash() {
    if (game.inputLocked) return;
    dashArm = 0.28;
  }

  @override
  Future<void> onLoad() async {
    add(CircleHitbox(radius: 18));
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is! GlowStar || other.taken) return;
    other.taken = true;
    game.collectStar(other.starId);
    other.removeFromParent();
  }

  @override
  void update(double dt) {
    super.update(dt);
    time += dt;
    if (game.inputLocked) {
      velocity.setZero();
      gait = 0;
      return;
    }

    final wish = _wish();
    final hot = game.joystick.intensity > 0.93;
    if (hot && !_stickHot) tryDash();
    _stickHot = hot;
    if (dashCool > 0) dashCool -= dt;
    if (dashArm > 0) {
      dashArm -= dt;
      if (dashCool <= 0 && wish.length > 0.2) {
        dash = 0.2;
        dashCool = 0.62;
        dashArm = 0;
      }
    }
    if (dash > 0) dash -= dt;
    gait = wish.length.clamp(0.0, 1.0);
    velocity
      ..setFrom(wish)
      ..scale(speed * (dash > 0 ? 2.7 : 1));
    position.addScaled(velocity, dt);
    position.x = position.x.clamp(bounds.left, bounds.right);
    position.y = position.y.clamp(bounds.top, bounds.bottom);
    if (velocity.x.abs() > 12) facing = velocity.x > 0 ? 1 : -1;

    final wearsTrail = game.journey.data.wears('estela');
    if (wearsTrail && gait > 0.05) {
      trail.add(position.clone());
      if (trail.length > 16) trail.removeAt(0);
    } else if (trail.isNotEmpty) {
      trail.removeAt(0);
    }
  }

  Vector2 _wish() {
    final stick = game.joystick.relativeDelta;
    if (game.joystick.intensity > 0.08) {
      final pulled = stick.clone();
      if (pulled.length2 > 1) pulled.normalize();
      return pulled;
    }

    var x = 0.0;
    var y = 0.0;
    final keys = game.keys;
    if (keys.contains(LogicalKeyboardKey.arrowLeft) || keys.contains(LogicalKeyboardKey.keyA)) x -= 1;
    if (keys.contains(LogicalKeyboardKey.arrowRight) || keys.contains(LogicalKeyboardKey.keyD)) x += 1;
    if (keys.contains(LogicalKeyboardKey.arrowUp) || keys.contains(LogicalKeyboardKey.keyW)) y -= 1;
    if (keys.contains(LogicalKeyboardKey.arrowDown) || keys.contains(LogicalKeyboardKey.keyS)) y += 1;
    final wish = Vector2(x, y);
    if (wish.length2 == 0) return wish;
    wish.normalize();
    return wish;
  }

  @override
  void render(Canvas canvas) {
    final data = game.journey.data;
    final reduced = data.reducedMotion;
    final center = Offset(size.x / 2, size.y / 2);

    // Light aura — grows with collected light
    final lightLevel = data.light;
    if (lightLevel > 0) {
      final auraRadius = 28.0 + lightLevel * 1.2;
      final auraAlpha = (0.04 + lightLevel * 0.008).clamp(0.0, 0.18);
      final auraPulse = reduced ? 1.0 : 1 + math.sin(time * 2) * 0.12;
      canvas.drawCircle(
        center,
        auraRadius * auraPulse,
        Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: auraAlpha),
      );
      canvas.drawCircle(
        center,
        auraRadius * auraPulse * 0.6,
        Paint()..color = const Color(0xFFF6E29A).withValues(alpha: auraAlpha * 0.6),
      );
    }

    if (data.wears('estela')) {
      for (var i = 0; i < trail.length; i++) {
        final local = trail[i] - position + (size / 2);
        final alpha = (i + 1) / trail.length;
        canvas.drawCircle(
          Offset(local.x, local.y),
          2.4,
          Paint()..color = const Color(0xFFF6E29A).withValues(alpha: 0.15 + alpha * 0.5),
        );
      }
    }

    if (dash > 0) {
      for (var i = 1; i <= 4; i++) {
        canvas.drawCircle(
          center + Offset(-facing * i * 9, 6),
          4.2 - i * 0.6,
          Paint()..color = const Color(0xFFFFF1B8).withValues(alpha: 0.18 * (5 - i)),
        );
      }
    }

    final bob = reduced ? 0.0 : math.sin(time * 11).abs() * gait * -3;
    final blink = !reduced && (time % 3.4) < 0.12;
    canvas.save();
    canvas.translate(center.dx, center.dy + bob);
    canvas.scale(facing, 1);
    paintLittlePrince(
      canvas,
      time: time,
      gait: gait,
      blink: blink,
      roseTint: data.wears('rosa'),
      longScarf: data.wears('bufanda'),
      hat: data.wears('sombrero'),
      reduced: reduced,
    );
    canvas.restore();

    if (data.wears('luciernaga') || data.light > 0) {
      final flies = data.wears('luciernaga') ? 4 : 1;
      for (var i = 0; i < flies; i++) {
        final angle = time * (reduced ? 0.2 : 1.6) + i * 1.7;
        canvas.drawCircle(
          center + Offset(math.cos(angle) * (20 + i * 5), math.sin(angle * 1.2) * 14 - 8),
          data.wears('luciernaga') ? 2.6 : 1.8,
          Paint()..color = data.wears('luciernaga') ? const Color(0xFFF6E29A) : const Color(0xFFD6ECFF),
        );
      }
    }
  }
}
