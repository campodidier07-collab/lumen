import 'package:flutter/material.dart';

/// Cielo lento. La noche ocupa el tramo final (y el inicio) del ciclo.
Color skyTint(double phase) {
  const colors = <Color>[
    Color(0xFF141226),
    Color(0xFF141226),
    Color(0xFF7A5C70),
    Color(0xFF8AA6C4),
    Color(0xFF6E5A86),
    Color(0xFF141226),
  ];
  const stops = <double>[0, 0.16, 0.34, 0.56, 0.74, 1];
  final p = phase.clamp(0.0, 1.0);
  for (var i = 0; i < stops.length - 1; i++) {
    if (p <= stops[i + 1]) {
      final span = stops[i + 1] - stops[i];
      final t = span == 0 ? 0.0 : (p - stops[i]) / span;
      return Color.lerp(colors[i], colors[i + 1], t)!;
    }
  }
  return colors.last;
}

String skyPhaseName(double phase) {
  if (phase < 0.16) return 'noche';
  if (phase < 0.34) return 'amanecer';
  if (phase < 0.58) return 'día';
  if (phase < 0.74) return 'atardecer';
  return 'noche';
}

bool skyIsNight(double phase) => phase < 0.16 || phase >= 0.74;
