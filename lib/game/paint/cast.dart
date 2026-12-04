import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Elenco dibujado a mano. El origen de cada función está en el pecho del personaje.
void paintLittlePrince(
  Canvas canvas, {
  required double time,
  required double gait,
  required bool blink,
  required bool roseTint,
  required bool longScarf,
  required bool hat,
  required bool reduced,
}) {
  final step = reduced ? 0.0 : math.sin(time * 11) * gait * 6;
  final scarfWave = reduced ? 0.0 : math.sin(time * 3.2) * (longScarf ? 10 : 6);
  final cloak = roseTint ? const Color(0xFFE7A0B4) : const Color(0xFFC5DCF6);
  final cloakDeep = roseTint ? const Color(0xFFC56D86) : const Color(0xFF8FB4DE);
  final scarf = longScarf ? const Color(0xFFF3D48A) : const Color(0xFFD7E4F4);

  canvas.drawOval(
    Rect.fromCenter(center: Offset(0, 30), width: 28, height: 8),
    Paint()..color = const Color(0x44080A14),
  );

  final scarfLen = longScarf ? 34.0 : 22.0;
  final ribbon = Path()
    ..moveTo(-4, -6)
    ..quadraticBezierTo(-16 + scarfWave, 6, -scarfLen, 16 + scarfWave * 0.4)
    ..lineTo(-scarfLen + 5, 20 + scarfWave * 0.3)
    ..quadraticBezierTo(-12, 10, -1, -2)
    ..close();
  canvas.drawPath(ribbon, Paint()..color = scarf);
  canvas.drawCircle(Offset(-scarfLen + 2, 18 + scarfWave * 0.35), 3.2, Paint()..color = const Color(0xFFFFF6D8));

  final cape = Path()
    ..moveTo(-8, -4)
    ..lineTo(-16 - gait * 2, 26)
    ..quadraticBezierTo(0, 32, 16 + gait * 2, 26)
    ..lineTo(8, -4)
    ..close();
  canvas.drawPath(cape, Paint()..color = cloak);
  canvas.drawLine(const Offset(0, -2), Offset(0, 24), Paint()..color = cloakDeep..strokeWidth = 1.4);

  _boot(canvas, Offset(-7, 16 + step), cloakDeep);
  _boot(canvas, Offset(7, 16 - step), cloakDeep);

  canvas.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(-8, -8, 16, 22), const Radius.circular(6)),
    Paint()..color = const Color(0xFFFFF7EE),
  );
  canvas.drawRect(const Rect.fromLTWH(-8, 8, 16, 3), Paint()..color = const Color(0xFFF3D48A));

  canvas.drawCircle(const Offset(0, -18), 12, Paint()..color = const Color(0xFFFFF1E4));
  final hair = Path()
    ..moveTo(-11, -18)
    ..quadraticBezierTo(-4, -34, 10, -22)
    ..quadraticBezierTo(2, -26, -6, -20)
    ..close();
  canvas.drawPath(hair, Paint()..color = const Color(0xFF6E5438));

  if (hat) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -36, 14, 10), const Radius.circular(4)),
      Paint()..color = const Color(0xFF6E6288),
    );
    canvas.drawOval(const Rect.fromLTWH(-14, -28, 28, 7), Paint()..color = const Color(0xFF564E74));
  }

  _face(canvas, const Offset(0, -16), 12, blink: blink, look: 0.35, happy: gait > 0.2);

  canvas.save();
  canvas.translate(18, -4 + (reduced ? 0 : math.sin(time * 2.4) * 3));
  paintStarFriend(canvas, time, blink: blink);
  canvas.restore();
}

void paintStarFriend(Canvas canvas, double time, {required bool blink}) {
  final bob = math.sin(time * 4) * 1.5;
  canvas.drawCircle(Offset(0, bob), 8, Paint()..color = const Color(0x66D6ECFF));
  canvas.drawCircle(Offset(0, bob), 5.5, Paint()..color = const Color(0xFFEFF7FF));
  _face(canvas, Offset(0, bob), 5.5, blink: blink, look: 0.2, happy: true, tiny: true);
}

void paintFox(
  Canvas canvas, {
  required double time,
  required bool blink,
  required bool happy,
  required bool confused,
}) {
  final wag = math.sin(time * (happy ? 8 : 2.2)) * (happy ? 0.5 : 0.18);
  canvas.drawOval(Rect.fromCenter(center: Offset(2, 22), width: 36, height: 8), Paint()..color = const Color(0x44080A14));

  canvas.save();
  canvas.translate(-16, 8);
  canvas.rotate(wag);
  final tail = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-18, -8, -26, 2)
    ..quadraticBezierTo(-18, 8, 0, 6)
    ..close();
  canvas.drawPath(tail, Paint()..color = const Color(0xFFE4893E));
  canvas.drawCircle(const Offset(-24, 2), 5, Paint()..color = const Color(0xFFFFF6EC));
  canvas.restore();

  canvas.drawOval(Rect.fromCenter(center: Offset(4, 10), width: 36, height: 20), Paint()..color = const Color(0xFFE4893E));
  canvas.drawOval(Rect.fromCenter(center: Offset(8, 12), width: 16, height: 10), Paint()..color = const Color(0xFFFFF3E6));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-2, 16, 6, 8), const Radius.circular(2)), Paint()..color = const Color(0xFFC96A2E));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(10, 16, 6, 8), const Radius.circular(2)), Paint()..color = const Color(0xFFC96A2E));

  canvas.drawCircle(const Offset(16, -2), 12, Paint()..color = const Color(0xFFE4893E));
  final earL = Path()
    ..moveTo(8, -8)
    ..lineTo(6, -22)
    ..lineTo(16, -10)
    ..close();
  final earR = Path()
    ..moveTo(18, -10)
    ..lineTo(24, -24)
    ..lineTo(26, -8)
    ..close();
  canvas.drawPath(earL, Paint()..color = const Color(0xFFE4893E));
  canvas.drawPath(earR, Paint()..color = const Color(0xFFE4893E));
  canvas.drawPath(earL, Paint()..color = const Color(0xFFFFB7C0)..style = PaintingStyle.stroke..strokeWidth = 2);
  _face(canvas, const Offset(18, -1), 10, blink: blink, look: 0.55, happy: happy, worried: confused);
  canvas.drawOval(Rect.fromCenter(center: Offset(24, 2), width: 5, height: 3.5), Paint()..color = const Color(0xFF2C241C));
}

void paintRoseSpirit(Canvas canvas, {required double time, required bool blink, required double look}) {
  final wave = math.sin(time * 2.5) * 0.4;
  canvas.drawLine(const Offset(0, 8), const Offset(0, 28), Paint()..color = const Color(0xFF5E8A55)..strokeWidth = 3);
  canvas.save();
  canvas.translate(-12, 4);
  canvas.rotate(-0.6 + wave);
  canvas.drawOval(const Rect.fromLTWH(0, -3, 16, 7), Paint()..color = const Color(0xFF7EAA6A));
  canvas.restore();
  canvas.save();
  canvas.translate(12, 2);
  canvas.rotate(0.5 - wave + look * 0.2);
  canvas.drawOval(const Rect.fromLTWH(-16, -3, 16, 7), Paint()..color = const Color(0xFF8FBE78));
  canvas.restore();

  const center = Offset(0, -8);
  final petal = Paint()..color = const Color(0xFFFFC2D1);
  for (var i = 0; i < 6; i++) {
    final angle = i * math.pi / 3 + time * 0.2;
    canvas.drawCircle(center + Offset(math.cos(angle), math.sin(angle)) * 12, 8, petal);
  }
  canvas.drawCircle(center, 10, Paint()..color = const Color(0xFFFFF1E6));
  _face(canvas, center, 10, blink: blink, look: look, happy: true);
}

void paintClockChild(Canvas canvas, {required double time, required bool blink, required double look}) {
  canvas.drawOval(Rect.fromCenter(center: Offset(0, 26), width: 22, height: 6), Paint()..color = const Color(0x33080A14));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, 12, 5, 12), const Radius.circular(2)), Paint()..color = const Color(0xFF8C7B58));
  canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 12, 5, 12), const Radius.circular(2)), Paint()..color = const Color(0xFF8C7B58));
  canvas.drawCircle(const Offset(0, -2), 16, Paint()..color = const Color(0xFFFFF6DE));
  canvas.drawCircle(
    const Offset(0, -2),
    16,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFC6B56A),
  );
  canvas.drawLine(
    const Offset(0, -2),
    Offset(math.cos(time * 0.8) * 8, -2 + math.sin(time * 0.8) * 8),
    Paint()..color = const Color(0xFF8C7B58)..strokeWidth = 1.6,
  );
  _face(canvas, const Offset(0, -4), 11, blink: blink, look: look, happy: true);
}

void paintCloudSinger(Canvas canvas, {required double time, required bool blink, required bool singing, required double look}) {
  final puff = singing ? 2.0 : 0.0;
  canvas.drawCircle(Offset(-10, 4), 12 + puff, Paint()..color = const Color(0xFFF7FBFF));
  canvas.drawCircle(Offset(10, 6), 11 + puff, Paint()..color = const Color(0xFFF7FBFF));
  canvas.drawCircle(Offset(0, -2), 16 + puff, Paint()..color = const Color(0xFFFFFFFF));
  canvas.drawOval(Rect.fromCenter(center: Offset(0, 22), width: 20, height: 6), Paint()..color = const Color(0x228FB4D4));
  _face(canvas, const Offset(0, -2), 12, blink: blink, look: look, happy: true, open: singing);
  if (singing) {
    for (var i = 0; i < 3; i++) {
      final y = -20 - i * 8 - (time * 20 % 8);
      canvas.drawCircle(Offset(14 + i * 4, y), 2.2, Paint()..color = const Color(0xFFB7D4F2));
    }
  }
}

void paintDreamMoth(Canvas canvas, {required double time, required bool blink, required double look}) {
  final flap = math.sin(time * 6) * 0.35;
  canvas.save();
  canvas.translate(-6, 0);
  canvas.rotate(-0.5 + flap);
  _wing(canvas, const Color(0xFFD8C8F4));
  canvas.restore();
  canvas.save();
  canvas.translate(6, 0);
  canvas.rotate(0.5 - flap);
  _wing(canvas, const Color(0xFFCDB6EE));
  canvas.restore();
  final body = Path()
    ..moveTo(0, -16)
    ..lineTo(8, 0)
    ..lineTo(0, 16)
    ..lineTo(-8, 0)
    ..close();
  canvas.drawPath(body, Paint()..color = const Color(0xFFF7F2FF));
  canvas.drawLine(const Offset(-2, -18), const Offset(-6, -26), Paint()..strokeWidth = 1.2);
  canvas.drawLine(const Offset(2, -18), const Offset(6, -26), Paint()..strokeWidth = 1.2);
  canvas.drawCircle(const Offset(-6, -26), 2, Paint()..color = const Color(0xFFF3D48A));
  canvas.drawCircle(const Offset(6, -26), 2, Paint()..color = const Color(0xFFF3D48A));
  _face(canvas, const Offset(0, -2), 8, blink: blink, look: look, happy: true);
}

void _wing(Canvas canvas, Color color) {
  final wing = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-20, -16, -8, -28)
    ..quadraticBezierTo(6, -18, 0, 0)
    ..close();
  canvas.drawPath(wing, Paint()..color = color);
}

void _boot(Canvas canvas, Offset top, Color color) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(top.dx - 4, top.dy, 8, 12), const Radius.circular(3)),
    Paint()..color = color,
  );
  canvas.drawOval(Rect.fromCenter(center: Offset(top.dx, top.dy + 12), width: 10, height: 4), Paint()..color = const Color(0xFF5C4A38));
}

void _face(
  Canvas canvas,
  Offset center,
  double radius, {
  required bool blink,
  required double look,
  required bool happy,
  bool worried = false,
  bool open = false,
  bool tiny = false,
}) {
  final eye = radius * (tiny ? 0.16 : 0.13);
  final gap = radius * 0.38;
  final pupil = look.clamp(-1.0, 1.0) * eye;
  if (blink) {
    canvas.drawLine(center + Offset(-gap - eye, -1), center + Offset(-gap + eye, -1), Paint()..strokeWidth = 1.3);
    canvas.drawLine(center + Offset(gap - eye, -1), center + Offset(gap + eye, -1), Paint()..strokeWidth = 1.3);
  } else {
    for (final side in const [-1.0, 1.0]) {
      final eyeCenter = center + Offset(side * gap, -radius * 0.08);
      canvas.drawCircle(eyeCenter, eye, Paint()..color = const Color(0xFF2C2834));
      canvas.drawCircle(eyeCenter + Offset(pupil, 0), eye * 0.35, Paint()..color = const Color(0xFFFFFFFF));
    }
  }
  canvas.drawCircle(center + Offset(-radius * 0.55, radius * 0.15), radius * 0.16, Paint()..color = const Color(0x55E7A0B4));
  canvas.drawCircle(center + Offset(radius * 0.55, radius * 0.15), radius * 0.16, Paint()..color = const Color(0x55E7A0B4));
  if (open) {
    canvas.drawOval(
      Rect.fromCenter(center: center + Offset(0, radius * 0.38), width: radius * 0.5, height: radius * 0.36),
      Paint()..color = const Color(0xFF6E5470),
    );
    return;
  }
  final mouth = Path();
  final my = center.dy + radius * (worried ? 0.42 : 0.32);
  mouth.moveTo(center.dx - radius * 0.28, my);
  if (worried) {
    mouth.quadraticBezierTo(center.dx, my + radius * 0.05, center.dx + radius * 0.28, my - radius * 0.08);
  } else if (happy) {
    mouth.quadraticBezierTo(center.dx, my + radius * 0.28, center.dx + radius * 0.28, my);
  } else {
    mouth.quadraticBezierTo(center.dx, my + radius * 0.12, center.dx + radius * 0.22, my);
  }
  canvas.drawPath(
    mouth,
    Paint()
      ..color = const Color(0xFF6E5470)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tiny ? 0.8 : 1.3
      ..strokeCap = StrokeCap.round,
  );
}
