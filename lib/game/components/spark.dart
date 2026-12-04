import 'dart:math' as math;

import 'package:flutter/material.dart';

void drawSpark(Canvas canvas, Offset center, double radius, Color color) {
  final glow = Paint()..color = color.withValues(alpha: 0.28);
  canvas.drawCircle(center, radius * 1.7, glow);

  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..lineTo(center.dx + radius * 0.28, center.dy - radius * 0.28)
    ..lineTo(center.dx + radius, center.dy)
    ..lineTo(center.dx + radius * 0.28, center.dy + radius * 0.28)
    ..lineTo(center.dx, center.dy + radius)
    ..lineTo(center.dx - radius * 0.28, center.dy + radius * 0.28)
    ..lineTo(center.dx - radius, center.dy)
    ..lineTo(center.dx - radius * 0.28, center.dy - radius * 0.28)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
  canvas.drawCircle(center, radius * 0.28, Paint()..color = const Color(0xFFFFF8E4));
}

double sway(double time, double speed, double amount) => math.sin(time * speed) * amount;
