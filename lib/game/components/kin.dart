import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../lumen_game.dart';
import '../paint/cast.dart';

enum KinKind { rose, clock, cloud, moth }

class Kin extends PositionComponent with HasGameReference<LumenGame> {
  Kin({
    required this.kind,
    required this.lines,
    required Vector2 position,
  }) : super(position: position, size: Vector2(78, 86), anchor: Anchor.bottomCenter, priority: 14);

  final KinKind kind;
  final List<String> lines;
  double time = 0;
  int line = 0;
  bool near = false;
  bool _wasNear = false;

  @override
  void update(double dt) {
    super.update(dt);
    time += dt;
    final distance = position.distanceTo(game.traveler.position);
    near = distance < 120;
    if (near && !_wasNear) {
      line = (line + 1) % lines.length;
    }
    _wasNear = near;
  }

  @override
  void render(Canvas canvas) {
    final look = ((game.traveler.position.x - position.x) / 90).clamp(-1.0, 1.0);
    final blink = !game.journey.data.reducedMotion && (time % 3.8) < 0.12;
    final bob = game.journey.data.reducedMotion ? 0.0 : math.sin(time * 2) * 3;
    canvas.save();
    canvas.translate(size.x / 2, size.y * 0.62 + bob);
    switch (kind) {
      case KinKind.rose:
        paintRoseSpirit(canvas, time: time, blink: blink, look: look);
        break;
      case KinKind.clock:
        paintClockChild(canvas, time: time, blink: blink, look: look);
        break;
      case KinKind.cloud:
        paintCloudSinger(canvas, time: time, blink: blink, singing: near, look: look);
        break;
      case KinKind.moth:
        paintDreamMoth(canvas, time: time, blink: blink, look: look);
        break;
    }
    canvas.restore();
    if (near) {
      _bubble(canvas, lines[line]);
    }
  }

  void _bubble(Canvas canvas, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Color(0xFF2C2438), fontSize: 11, height: 1.25),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: 128);
    final width = painter.width + 16;
    final height = painter.height + 12;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH((size.x - width) / 2, -height - 4, width, height),
      const Radius.circular(12),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFFFFF6EA));
    painter.paint(canvas, Offset(rect.left + 8, rect.top + 6));
  }
}
