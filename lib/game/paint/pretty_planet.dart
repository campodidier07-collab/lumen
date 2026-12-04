import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/world.dart';

void paintPrettyPlanet(
  Canvas canvas,
  Offset center,
  double radius,
  PlanetDef def, {
  required double time,
  required bool open,
  required bool remembered,
}) {
  final alpha = open ? 1.0 : 0.42;
  final sphere = Rect.fromCircle(center: center, radius: radius);

  final halo = Paint()
    ..shader = RadialGradient(
      colors: [
        def.glow.withValues(alpha: 0.42 * alpha),
        def.glow.withValues(alpha: 0),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: radius * 1.7));
  canvas.drawCircle(center, radius * 1.7, halo);

  canvas.drawOval(
    Rect.fromCenter(center: center + Offset(0, radius * 0.92), width: radius * 1.35, height: radius * 0.28),
    Paint()..color = const Color(0xFF07060E).withValues(alpha: 0.45 * alpha),
  );

  if (def.ring) {
    _ring(canvas, center, radius, const Color(0xFFF6E2A4).withValues(alpha: 0.85 * alpha));
  }

  canvas.save();
  canvas.clipPath(Path()..addOval(sphere));

  final body = Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.42, -0.48),
      radius: 1.05,
      colors: [
        def.glow.withValues(alpha: alpha),
        def.core.withValues(alpha: alpha),
        Color.lerp(def.core, const Color(0xFF1A1020), 0.55)!.withValues(alpha: alpha),
      ],
      stops: const [0.0, 0.42, 1],
    ).createShader(sphere);
  canvas.drawCircle(center, radius, body);

  _surface(canvas, center, radius, def.id, time, alpha);

  final shade = Paint()
    ..shader = LinearGradient(
      begin: const Alignment(-0.2, -0.2),
      end: const Alignment(1.1, 0.4),
      colors: [
        const Color(0x00FFFFFF),
        const Color(0x00000000),
        const Color(0xAA120C18),
      ],
      stops: const [0.0, 0.55, 1],
    ).createShader(sphere);
  canvas.drawCircle(center, radius, shade);
  canvas.restore();

  canvas.drawCircle(
    center,
    radius - 1,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = def.glow.withValues(alpha: 0.7 * alpha),
  );

  if (def.ring) {
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(center.dx - radius * 2, center.dy - 1, center.dx + radius * 2, center.dy + radius * 2));
    _ring(canvas, center, radius, const Color(0xFFFFF6D2).withValues(alpha: alpha));
    canvas.restore();
  }

  final moonAngle = time * 0.45 + def.x * 0.01;
  final moon = center + Offset(math.cos(moonAngle), math.sin(moonAngle * 0.85)) * (radius + 16);
  canvas.drawCircle(moon, remembered ? 6 : 4.5, Paint()..color = const Color(0xFFF7E7C0).withValues(alpha: alpha));
  canvas.drawCircle(
    moon + const Offset(2, -1.5),
    remembered ? 4.2 : 3.2,
    Paint()..color = Color.lerp(def.core, const Color(0xFF141226), 0.35)!.withValues(alpha: alpha),
  );

  if (remembered) {
    final spark = center + Offset(math.cos(time * 1.6), math.sin(time * 1.6)) * (radius + 8);
    canvas.drawCircle(spark, 3.2, Paint()..color = const Color(0xFFFFF1B8));
  }
}

void _ring(Canvas canvas, Offset center, double radius, Color color) {
  canvas.drawOval(
    Rect.fromCenter(center: center, width: radius * 2.85, height: radius * 0.62),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = color,
  );
  canvas.drawOval(
    Rect.fromCenter(center: center, width: radius * 2.45, height: radius * 0.48),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
        ..color = color.withValues(alpha: (color.a * 0.7).clamp(0, 1)),
  );
}

void _surface(Canvas canvas, Offset center, double radius, PlanetId id, double time, double alpha) {
  final drift = math.sin(time * 0.6) * 3;
  switch (id) {
    case PlanetId.roses:
      paintRoseIcon(canvas, center + Offset(-radius * 0.15, radius * 0.05), radius * 0.28, alpha);
      paintRoseIcon(canvas, center + Offset(radius * 0.32, -radius * 0.08), radius * 0.18, alpha);
      canvas.drawOval(
        Rect.fromCenter(center: center + Offset(0, radius * 0.28), width: radius * 1.1, height: radius * 0.22),
        Paint()..color = const Color(0xFFB85C78).withValues(alpha: 0.35 * alpha),
      );
      break;
    case PlanetId.fox:
      _foxMark(canvas, center + Offset(drift, 2), radius * 0.34, alpha);
      canvas.drawOval(
        Rect.fromCenter(center: center + Offset(-radius * 0.2, radius * 0.22), width: radius * 0.7, height: radius * 0.16),
        Paint()..color = const Color(0xFF8C4E28).withValues(alpha: 0.35 * alpha),
      );
      break;
    case PlanetId.time:
      _clockMark(canvas, center, radius * 0.46, time, alpha);
      break;
    case PlanetId.rain:
      for (var i = 0; i < 3; i++) {
        final y = center.dy - radius * 0.12 + i * radius * 0.16;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(center.dx + math.sin(time + i) * 4, y), width: radius * 0.9, height: radius * 0.16),
          Paint()..color = const Color(0xFFF4FBFF).withValues(alpha: 0.28 * alpha),
        );
      }
      for (var i = 0; i < 4; i++) {
        canvas.drawLine(
          center + Offset(-radius * 0.2 + i * 8, radius * 0.05),
          center + Offset(-radius * 0.28 + i * 8, radius * 0.28),
          Paint()
            ..color = const Color(0xFFEFF7FF).withValues(alpha: 0.7 * alpha)
            ..strokeWidth = 1.4,
        );
      }
      break;
    case PlanetId.dreams:
      paintDiamond(canvas, center + const Offset(-8, -2), radius * 0.22, const Color(0xFFF7F1FF).withValues(alpha: 0.9 * alpha));
      paintDiamond(canvas, center + Offset(radius * 0.28, radius * 0.12), radius * 0.12, const Color(0xFFE7C8FF).withValues(alpha: alpha));
      paintDiamond(canvas, center + Offset(-radius * 0.22, radius * 0.2), radius * 0.1, const Color(0xFFB9A4E4).withValues(alpha: alpha));
      break;
  }
}

void paintRoseIcon(Canvas canvas, Offset center, double radius, double alpha) {
  final petal = Paint()..color = const Color(0xFFFFF0F4).withValues(alpha: 0.92 * alpha);
  for (var i = 0; i < 5; i++) {
    final angle = i * math.pi * 2 / 5 - math.pi / 2;
    canvas.drawCircle(center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.55, radius * 0.48, petal);
  }
  canvas.drawCircle(center, radius * 0.32, Paint()..color = const Color(0xFFE25C7A).withValues(alpha: alpha));
}

void _foxMark(Canvas canvas, Offset center, double radius, double alpha) {
  final fur = Paint()..color = const Color(0xFFFFE1C4).withValues(alpha: 0.95 * alpha);
  final ears = Path()
    ..moveTo(center.dx - radius * 0.55, center.dy)
    ..lineTo(center.dx - radius * 0.35, center.dy - radius)
    ..lineTo(center.dx - radius * 0.05, center.dy - radius * 0.15)
    ..moveTo(center.dx + radius * 0.55, center.dy)
    ..lineTo(center.dx + radius * 0.35, center.dy - radius)
    ..lineTo(center.dx + radius * 0.05, center.dy - radius * 0.15);
  canvas.drawPath(
    ears,
    Paint()
      ..color = const Color(0xFFFFF6EC).withValues(alpha: alpha)
      ..style = PaintingStyle.fill,
  );
  canvas.drawCircle(center + Offset(0, radius * 0.15), radius * 0.62, fur);
  canvas.drawCircle(center + Offset(0, radius * 0.28), radius * 0.22, Paint()..color = const Color(0xFF2A211C).withValues(alpha: alpha));
}

void _clockMark(Canvas canvas, Offset center, double radius, double time, double alpha) {
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFFFF8E4).withValues(alpha: 0.9 * alpha),
  );
  canvas.drawLine(
    center,
    center + Offset(math.cos(time * 0.5) * radius * 0.7, math.sin(time * 0.5) * radius * 0.7),
    Paint()
      ..color = const Color(0xFFFFF8E4).withValues(alpha: alpha)
      ..strokeWidth = 2,
  );
  canvas.drawCircle(center, 2, Paint()..color = const Color(0xFFFFF8E4).withValues(alpha: alpha));
}

void paintDiamond(Canvas canvas, Offset center, double radius, Color color) {
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..lineTo(center.dx + radius * 0.72, center.dy)
    ..lineTo(center.dx, center.dy + radius)
    ..lineTo(center.dx - radius * 0.72, center.dy)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}
