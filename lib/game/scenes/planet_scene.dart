import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../data/world.dart';
import '../components/kin.dart';
import '../components/star.dart';
import '../lumen_game.dart';
import '../paint/cast.dart';
import '../paint/pretty_planet.dart';

mixin PuzzlePiece on PositionComponent {
  bool solved = false;
  double reach = 88;

  void tryObserve();
}

class PlanetScene extends Component with HasGameReference<LumenGame> {
  PlanetScene(this.def);

  final PlanetDef def;
  bool _told = false;

  bool get puzzleComplete {
    final pieces = children.whereType<PuzzlePiece>();
    return pieces.isNotEmpty && pieces.every((piece) => piece.solved);
  }

  @override
  Future<void> onLoad() async {
    await add(PlanetHorizon(def));
    switch (def.id) {
      case PlanetId.roses:
        await add(RoseGarden());
        await add(Kin(
          kind: KinKind.rose,
          position: Vector2(-30, 58),
          lines: const [
            'El viento no pide permiso.',
            'Un pétalo en la mano se marchita. Corre.',
            'Tres rosas, y ninguna espera.',
          ],
        ));
        break;
      case PlanetId.fox:
        await add(FoxDance(position: Vector2(120, 18)));
        break;
      case PlanetId.time:
        await add(Constellation());
        await add(Kin(
          kind: KinKind.clock,
          position: Vector2(150, 52),
          lines: const [
            'No te quedes mirando: corre detrás de la que late.',
            'Si tardas, la figura se apaga entera.',
            'La última se abre un instante y vuelve a cerrarse.',
          ],
        ));
        break;
      case PlanetId.rain:
        await add(RainSong());
        await add(Kin(
          kind: KinKind.cloud,
          position: Vector2(-90, 48),
          lines: const [
            'Escucha una vez. Después yo no te marco el charco.',
            'Se mueven, y cada estrofa va más rápido.',
            'Si fallas el ritmo, la canto otra vez.',
          ],
        ));
        break;
      case PlanetId.dreams:
        await add(DreamCrossing());
        await add(Kin(
          kind: KinKind.moth,
          position: Vector2(-190, 30),
          lines: const [
            'El puente no se queda dormido.',
            'Si se cierra contigo encima, te devuelve.',
            'Shift es un salto de luz. Úsalo en el borde.',
          ],
        ));
        break;
    }
    await _stars();
  }

  Future<void> _stars() async {
    final spots = switch (def.id) {
      PlanetId.roses => const [(-250.0, -10.0), (250.0, 55.0)],
      PlanetId.fox => const [(-180.0, 60.0), (40.0, -16.0)],
      PlanetId.time => const [(-250.0, 70.0), (200.0, 72.0)],
      PlanetId.rain => const [(-230.0, 70.0), (210.0, 66.0)],
      PlanetId.dreams => const [(-220.0, -20.0), (230.0, -24.0)],
    };
    for (var i = 0; i < spots.length; i++) {
      final id = '${def.id.name}-$i';
      if (game.journey.data.foundStar(id)) continue;
      await add(GlowStar(starId: id, position: Vector2(spots[i].$1, spots[i].$2)));
    }
  }

  void observe(Vector2 at) {
    PuzzlePiece? best;
    var bestDistance = double.infinity;
    for (final piece in children.whereType<PuzzlePiece>()) {
      if (piece.solved) continue;
      final distance = piece.position.distanceTo(at);
      if (distance <= piece.reach && distance < bestDistance) {
        bestDistance = distance;
        best = piece;
      }
    }
    if (best == null) {
      game.flashHint('Nada cercano pide tu atención.');
      return;
    }
    best.tryObserve();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_told || game.inputLocked || !puzzleComplete) return;
    _told = true;
    game.onPlanetSolved(def);
  }
}

class PlanetHorizon extends PositionComponent with HasGameReference<LumenGame> {
  PlanetHorizon(this.def) : super(position: Vector2(0, 70), size: Vector2(1600, 560), anchor: Anchor.center);

  final PlanetDef def;

  @override
  void render(Canvas canvas) {
    final time = game.journey.data.reducedMotion ? 0.0 : game.sky.time;
    final far = Color.lerp(def.ground, const Color(0xFF1A1428), 0.35)!;
    final mid = def.ground;
    final near = Color.lerp(def.ground, const Color(0xFFFFFFFF), 0.22)!;
    _hill(canvas, far, 250, 46, time * 0.15);
    _hill(canvas, mid, 300, 34, time * 0.22 + 1);
    _hill(canvas, near, 345, 22, time * 0.18 + 2);
    switch (def.id) {
      case PlanetId.roses:
        for (final x in const [180.0, 420.0, 980.0, 1240.0]) {
          paintRoseIcon(canvas, Offset(x, 266 + math.sin(time + x) * 4), 8, 1);
          canvas.drawLine(
            Offset(x, 274),
            Offset(x, 302),
            Paint()
              ..color = const Color(0xFF6E8F62)
              ..strokeWidth = 2,
          );
        }
        break;
      case PlanetId.fox:
        for (final x in const [140.0, 360.0, 1080.0, 1320.0]) {
          _tree(canvas, Offset(x, 318), time, x);
        }
        break;
      case PlanetId.time:
        _giantClock(canvas, Offset(size.x / 2, 150), time);
        break;
      case PlanetId.rain:
        _lake(canvas, time);
        break;
      case PlanetId.dreams:
        _mistPeaks(canvas, time);
        break;
    }
  }

  void _hill(Canvas canvas, Color color, double crest, double amp, double phase) {
    final path = Path()..moveTo(0, crest);
    for (var x = 0.0; x <= size.x; x += 80) {
      final y = crest + math.sin(x * 0.01 + phase) * amp;
      path.quadraticBezierTo(x - 40, y - amp * 0.4, x, y);
    }
    path
      ..lineTo(size.x, size.y)
      ..lineTo(0, size.y)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _tree(Canvas canvas, Offset base, double time, double seed) {
    final lean = math.sin(time * 0.8 + seed) * 0.12;
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(lean);
    canvas.drawLine(Offset.zero, const Offset(0, -46), Paint()..color = const Color(0xFF8A5A3A)..strokeWidth = 4);
    canvas.drawCircle(const Offset(0, -62), 18, Paint()..color = const Color(0xFFE08A45));
    canvas.drawCircle(const Offset(-12, -50), 12, Paint()..color = const Color(0xFFD4763A));
    canvas.restore();
  }

  void _giantClock(Canvas canvas, Offset center, double time) {
    canvas.drawCircle(
      center,
      54,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0x66FFF1C4),
    );
    canvas.drawLine(
      center,
      center + Offset(math.cos(time * 0.25) * 36, math.sin(time * 0.25) * 36),
      Paint()
        ..color = const Color(0x88FFF1C4)
        ..strokeWidth = 2,
    );
  }

  void _lake(Canvas canvas, double time) {
    final rect = Rect.fromCenter(center: Offset(size.x / 2, 390), width: 520, height: 36 + math.sin(time) * 2);
    canvas.drawOval(rect, Paint()..color = const Color(0xFF8FBFDA));
    canvas.drawOval(rect.deflate(10), Paint()..color = const Color(0xFFD7EEF8));
  }

  void _mistPeaks(Canvas canvas, double time) {
    for (var i = 0; i < 5; i++) {
      final x = 180.0 + i * 280 + math.sin(time * 0.3 + i) * 8;
      paintDiamond(canvas, Offset(x, 210), 34, const Color(0x33E6DEF8));
    }
  }
}

class SparkBurst extends PositionComponent {
  SparkBurst(Vector2 position) : super(position: position, anchor: Anchor.center, priority: 30);

  double life = 0.72;
  static final _rng = math.Random();
  final _px = <double>[];
  final _py = <double>[];
  final _vx = <double>[];
  final _vy = <double>[];
  final _sz = <double>[];
  final _ml = <double>[];
  final _lf = <double>[];
  static const _count = 16;
  bool _init = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (!_init) {
      _init = true;
      for (var i = 0; i < _count; i++) {
        final angle = i / _count * math.pi * 2 + (_rng.nextDouble() - 0.5) * 0.35;
        final speed = 80 + _rng.nextDouble() * 90;
        _px.add(0); _py.add(0);
        _vx.add(math.cos(angle) * speed);
        _vy.add(math.sin(angle) * speed);
        _sz.add(2.0 + _rng.nextDouble() * 2.0);
        final l = 0.45 + _rng.nextDouble() * 0.35;
        _ml.add(l); _lf.add(l);
      }
    }
    life -= dt;
    if (life <= 0) { removeFromParent(); return; }
    for (var i = 0; i < _count; i++) {
      _lf[i] -= dt;
      _vx[i] *= 0.95;
      _vy[i] = _vy[i] * 0.95 + 45 * dt;
      _px[i] += _vx[i] * dt;
      _py[i] += _vy[i] * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _px.length; i++) {
      if (_lf[i] <= 0) continue;
      final t = (1 - _lf[i] / _ml[i]).clamp(0.0, 1.0);
      final a = (1 - t).clamp(0.0, 1.0);
      final r = _sz[i] * (1 - t * 0.4);
      canvas.drawCircle(Offset(_px[i], _py[i]), r * 2.2,
        Paint()..color = const Color(0xFFF6E29A).withValues(alpha: a * 0.1));
      canvas.drawCircle(Offset(_px[i], _py[i]), r,
        Paint()..color = (i.isEven ? const Color(0xFFF6E29A) : const Color(0xFFFFF8E8)).withValues(alpha: a * 0.8));
      canvas.drawCircle(Offset(_px[i], _py[i]), r * 0.3,
        Paint()..color = const Color(0xFFFFFFF0).withValues(alpha: a * 0.5));
    }
  }
}

class RoseGarden extends Component with HasGameReference<LumenGame> {
  final bushes = <RoseBush>[];
  LoosePetal? carried;

  @override
  Future<void> onLoad() async {
    final scene = parent!;
    for (final x in const [-150.0, 10.0, 170.0]) {
      final bush = RoseBush(position: Vector2(x, 46), garden: this);
      bushes.add(bush);
      await scene.add(bush);
    }
    for (var i = 0; i < 6; i++) {
      await scene.add(LoosePetal(index: i, garden: this));
    }
  }

  void deliver(RoseBush bush) {
    final petal = carried;
    if (petal == null) {
      game.flashHint('Primero atrapa un pétalo en el aire.');
      return;
    }
    if (bush.position.distanceTo(game.traveler.position) > 78) {
      game.flashHint('Acerca el pétalo a la rosa.');
      return;
    }
    bush.solved = true;
    carried = null;
    petal.removeFromParent();
    game.world.add(SparkBurst(bush.position.clone()));
    game.noteDiscovery();
    if (bushes.every((rose) => rose.solved)) {
      game.flashHint('El jardín vuelve a respirar.');
    } else {
      game.flashHint('Esa se abre. Quedan ${bushes.where((rose) => !rose.solved).length}.');
    }
  }

  bool _gustTold = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.inputLocked || bushes.every((rose) => rose.solved)) return;
    final blow = math.sin(game.sky.time * 2.2);
    if (blow.abs() > 0.45) {
      game.traveler.position.x += blow * 96 * dt;
      game.traveler.position.x = game.traveler.position.x.clamp(game.traveler.bounds.left, game.traveler.bounds.right);
      if (!_gustTold && blow > 0.85) {
        _gustTold = true;
        game.flashHint('El viento empuja. Corre contra él.');
      }
    }
  }
}

class RoseBush extends PositionComponent with HasGameReference<LumenGame>, PuzzlePiece {
  RoseBush({required Vector2 position, required this.garden})
      : super(position: position, size: Vector2(36, 64), anchor: Anchor.bottomCenter);

  final RoseGarden garden;

  @override
  void tryObserve() => garden.deliver(this);

  @override
  void render(Canvas canvas) {
    final lean = game.journey.data.reducedMotion
        ? 0.0
        : ((game.traveler.position.x - position.x).clamp(-60.0, 60.0)) / 180;
    canvas.save();
    canvas.translate(size.x / 2, size.y);
    canvas.rotate(lean);
    canvas.drawLine(Offset.zero, const Offset(0, -36), Paint()..color = const Color(0xFF5E8A55)..strokeWidth = 3);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-8, -20), width: 14, height: 7),
      Paint()..color = const Color(0xFF7EAA6A),
    );
    paintRoseIcon(canvas, const Offset(0, -44), solved ? 14 : 7, 1);
    canvas.restore();
  }
}

class LoosePetal extends PositionComponent with HasGameReference<LumenGame> {
  LoosePetal({required this.index, required this.garden})
      : super(size: Vector2.all(16), anchor: Anchor.center) {
    position = Vector2(-180 + index * 90, -30.0 - index * 18);
  }

  final int index;
  final RoseGarden garden;
  double carriedFor = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.inputLocked) return;
    if (identical(garden.carried, this)) {
      carriedFor += dt;
      position = game.traveler.position + Vector2(16, -18);
      if (carriedFor > 3.4) {
        garden.carried = null;
        carriedFor = 0;
        position = Vector2(game.traveler.position.x, -86);
        game.flashHint('El pétalo se marchita. Atrapa otro.');
      }
      return;
    }
    final blow = math.sin(game.sky.time * 2.2);
    position.y += dt * (78 + index * 14);
    position.x += blow * dt * (70 + index * 10);
    if (position.y > 70) {
      position.y = -90 - (index % 3) * 16;
      position.x = -180 + (index * 67) % 360;
    }
    if (position.x > 290) position.x = -290;
    if (position.x < -290) position.x = 290;
    if (garden.carried == null && position.distanceTo(game.traveler.position) < 34 && position.y < 60) {
      garden.carried = this;
      carriedFor = 0;
      game.flashHint('Pétalo en la mano. Llévalo ya a una rosa.');
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(math.sin(index + (garden.carried == this ? 0 : game.sky.time)));
    canvas.drawOval(
      const Rect.fromLTWH(-6, -3, 12, 6),
      Paint()..color = const Color(0xFFFFC2D1),
    );
    canvas.restore();
  }
}

enum DanceStep { left, right, up, down, still }

class FoxDance extends PositionComponent with HasGameReference<LumenGame>, PuzzlePiece {
  FoxDance({required Vector2 position}) : super(position: position, size: Vector2(96, 84), anchor: Anchor.center) {
    reach = 220;
  }

  static const _rounds = <List<DanceStep>>[
    [DanceStep.left, DanceStep.right],
    [DanceStep.up, DanceStep.down, DanceStep.still],
    [DanceStep.left, DanceStep.up, DanceStep.right, DanceStep.down],
    [DanceStep.still, DanceStep.right, DanceStep.up, DanceStep.left, DanceStep.down],
    [DanceStep.right, DanceStep.still, DanceStep.left, DanceStep.up, DanceStep.down, DanceStep.right],
    [DanceStep.down, DanceStep.left, DanceStep.up, DanceStep.still, DanceStep.right, DanceStep.left, DanceStep.down],
  ];

  int round = 0;
  int cursor = 0;
  bool showing = true;
  double beat = 0;
  double shake = 0;
  double hop = 0;
  double patience = 1.35;
  DanceStep? holding;
  double heldFor = 0;

  List<DanceStep> get song => _rounds[round];

  @override
  void tryObserve() {
    game.flashHint(showing ? 'Mira al zorro. Luego el paso desaparece.' : 'Tu turno. No te quedes quieto de más.');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (solved || game.inputLocked) return;
    if (shake > 0) shake -= dt;
    if (hop > 0) hop -= dt;
    beat += dt;

    if (showing) {
      if (beat > 0.48) {
        beat = 0;
        hop = 0.22;
        cursor++;
        if (cursor >= song.length) {
          showing = false;
          cursor = 0;
          holding = null;
          heldFor = 0;
          patience = 1.35;
          game.flashHint('Tu turno. Recuérdalo.');
        }
      }
      return;
    }

    patience -= dt;
    if (patience <= 0) {
      _fail('Se te fue el tiempo. Mira otra vez.');
      return;
    }

    final step = _readStep();
    if (step == null) {
      holding = null;
      heldFor = 0;
      return;
    }
    if (step != holding) {
      holding = step;
      heldFor = 0;
    }
    heldFor += dt;
    final needed = step == DanceStep.still ? 0.34 : 0.1;
    if (heldFor < needed) return;

    if (step == song[cursor]) {
      cursor++;
      hop = 0.35;
      holding = null;
      heldFor = 0;
      patience = 1.15;
      game.world.add(SparkBurst(position.clone()));
      if (cursor >= song.length) {
        round++;
        if (round >= _rounds.length) {
          solved = true;
          game.noteDiscovery();
          game.flashHint('El zorro se queda a tu lado.');
          return;
        }
        showing = true;
        cursor = 0;
        beat = 0;
        game.flashHint('Otro verso, más largo.');
      }
    } else if (step != DanceStep.still || song[cursor] == DanceStep.still) {
      _fail('Ese no era el paso.');
    }
  }

  void _fail(String message) {
    shake = 0.45;
    showing = true;
    cursor = 0;
    beat = 0;
    holding = null;
    heldFor = 0;
    patience = 1.35;
    game.flashHint(message);
  }

  DanceStep? _readStep() {
    final velocity = game.traveler.velocity;
    final horizontal = velocity.x.abs();
    final vertical = velocity.y.abs();
    if (vertical >= 36 && vertical >= horizontal) {
      return velocity.y < 0 ? DanceStep.up : DanceStep.down;
    }
    if (velocity.x < -36) return DanceStep.left;
    if (velocity.x > 36) return DanceStep.right;
    if (game.traveler.gait < 0.12) return DanceStep.still;
    return null;
  }

  DanceStep get _shown => showing ? song[cursor.clamp(0, song.length - 1)] : song[cursor.clamp(0, song.length - 1)];

  @override
  void render(Canvas canvas) {
    final bob = hop > 0 ? -10 * (hop / 0.35) : 0.0;
    var faceLeft = game.traveler.position.x < position.x;
    if (showing && !solved) {
      final step = _shown;
      if (step == DanceStep.left) faceLeft = true;
      if (step == DanceStep.right) faceLeft = false;
    }
    final blink = !game.journey.data.reducedMotion && (game.sky.time % 3.6) < 0.1;
    canvas.save();
    canvas.translate((shake > 0 ? math.sin(shake * 40) * 5 : 0) + size.x / 2, size.y / 2 + bob);
    if (faceLeft) canvas.scale(-1, 1);
    paintFox(
      canvas,
      time: game.sky.time,
      blink: blink,
      happy: hop > 0 || solved,
      confused: shake > 0,
    );
    canvas.restore();
    if (showing && !solved) _glyph(canvas, _shown);
    if (!showing && !solved) {
      final remain = (patience / 1.35).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.x / 2, -16), radius: 11),
        -math.pi / 2,
        remain * math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = remain < 0.35 ? const Color(0xFFE7A0B4) : const Color(0xFFFFF6D2),
      );
    }
    for (var i = 0; i < _rounds.length; i++) {
      canvas.drawCircle(
        Offset(18 + i * 16, 8),
        3.5,
        Paint()..color = i < round ? const Color(0xFFF3D48A) : const Color(0x55FFFFFF),
      );
    }
  }

  void _glyph(Canvas canvas, DanceStep step) {
    const color = Color(0xFFFFF6D2);
    final origin = Offset(size.x / 2, -22);
    if (step == DanceStep.still) {
      canvas.drawCircle(origin, 7, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
      canvas.drawCircle(origin, 2, Paint()..color = color);
      return;
    }
    final dir = switch (step) {
      DanceStep.left => const Offset(-1, 0),
      DanceStep.right => const Offset(1, 0),
      DanceStep.up => const Offset(0, -1),
      DanceStep.down => const Offset(0, 1),
      DanceStep.still => Offset.zero,
    };
    final tip = origin + dir * 9;
    final side = Offset(-dir.dy, dir.dx);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(origin.dx - dir.dx * 5 + side.dx * 6, origin.dy - dir.dy * 5 + side.dy * 6)
      ..lineTo(origin.dx - dir.dx * 5 - side.dx * 6, origin.dy - dir.dy * 5 - side.dy * 6)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }
}

class Constellation extends PositionComponent with HasGameReference<LumenGame>, PuzzlePiece {
  Constellation() : super(position: Vector2.zero(), anchor: Anchor.topLeft) {
    reach = 520;
  }

  static const _spots = <Offset>[
    Offset(-40, 10),
    Offset(-190, 55),
    Offset(210, -8),
    Offset(-90, -28),
    Offset(70, 62),
  ];

  static const _order = [0, 3, 1, 4, 2];

  final lit = <int>{};
  int cursor = 0;
  double fuse = 0;
  bool _toldWait = false;
  final Set<int> _inside = {};

  int get _next => _order[cursor.clamp(0, _order.length - 1)];

  bool get _eclipseOpen => (game.sky.time % 5.6) < 1.7;

  bool get _waitingEclipse => cursor == _order.length - 1 && !_eclipseOpen;

  Offset _at(int index) {
    final base = _spots[index];
    final t = game.sky.time;
    return base + Offset(math.sin(t * 0.9 + index) * 28, math.cos(t * 0.7 + index * 1.4) * 16);
  }

  @override
  void tryObserve() {
    game.flashHint(
      _waitingEclipse ? 'La última estrella se abre un instante. Quédate cerca.' : 'Corre a la que palpita. Si tardas, se apaga.',
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (solved || game.inputLocked) return;
    final traveler = game.traveler.position;
    if (cursor > 0) {
      final nearLast = _waitingEclipse && traveler.distanceTo(_vec(_at(_next))) < 78;
      if (!nearLast) {
        fuse -= dt;
        if (fuse <= 0) {
          _shatter();
          return;
        }
      }
    }
    final now = <int>{};
    for (var i = 0; i < _spots.length; i++) {
      if (traveler.distanceTo(_vec(_at(i))) < 34) now.add(i);
    }
    for (final entered in now.difference(_inside)) {
      _touch(entered);
    }
    if (now.contains(_next) && !lit.contains(_next)) _touch(_next);
    _inside
      ..clear()
      ..addAll(now);
  }

  void _shatter() {
    lit.clear();
    cursor = 0;
    fuse = 0;
    _toldWait = false;
    game.flashHint('La figura se apaga. Empieza otra vez.');
  }

  void _touch(int index) {
    if (solved || lit.contains(index)) return;
    if (index != _next) {
      if (cursor == 0) {
        game.flashHint('Esa todavía no. Sigue la que palpita.');
        return;
      }
      _shatter();
      return;
    }
    if (_waitingEclipse) {
      if (!_toldWait) {
        _toldWait = true;
        game.flashHint('Todavía cerrada. No te alejes.');
      }
      return;
    }
    _toldWait = false;
    lit.add(index);
    cursor++;
    fuse = cursor >= _order.length ? 0 : 2.7;
    game.world.add(SparkBurst(_vec(_at(index))));
    game.noteDiscovery();
    if (cursor >= _order.length) {
      solved = true;
      game.flashHint('La constelación recuerda cómo moverse.');
    }
  }

  Vector2 _vec(Offset spot) => Vector2(spot.dx, spot.dy);

  @override
  void render(Canvas canvas) {
    final time = game.sky.time;
    for (var i = 1; i < _order.length; i++) {
      if (!lit.contains(_order[i - 1]) || !lit.contains(_order[i])) continue;
      canvas.drawLine(_at(_order[i - 1]), _at(_order[i]), Paint()..color = const Color(0xFFF6E29A)..strokeWidth = 1.4);
    }
    for (var i = 0; i < _spots.length; i++) {
      final spot = _at(i);
      final isNext = !solved && cursor < _order.length && i == _next;
      final awake = isNext && !_waitingEclipse;
      final pulse = awake ? 12 + math.sin(time * 7) * 2 : 7.0;
      final color = lit.contains(i)
          ? const Color(0xFFFFF1B8)
          : awake
              ? const Color(0xFFF3D48A)
              : const Color(0xFF9AA4C4);
      paintDiamond(canvas, spot, pulse * 0.45, color);
      if (isNext && cursor > 0 && !_waitingEclipse) {
        final remain = (fuse / 2.7).clamp(0.0, 1.0);
        canvas.drawArc(
          Rect.fromCircle(center: spot, radius: 16),
          -math.pi / 2,
          remain * math.pi * 2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = remain < 0.35 ? const Color(0xFFE7A0B4) : const Color(0xFFFFF6D2),
        );
      }
      if (isNext && _waitingEclipse) {
        canvas.drawCircle(spot + const Offset(0, 16), 3, Paint()..color = const Color(0xFFF4E4BC));
      }
    }
    // Solved: pulsing constellation glow
    if (solved) {
      for (var i = 1; i < _order.length; i++) {
        canvas.drawLine(
          _at(_order[i - 1]),
          _at(_order[i]),
          Paint()
            ..color = const Color(0xFFF6E29A).withValues(alpha: 0.35 + 0.2 * math.sin(time * 2))
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round,
        );
      }
      for (var i = 0; i < _spots.length; i++) {
        final spot = _at(i);
        canvas.drawCircle(spot, 12, Paint()..color = const Color(0xFFF6E29A).withValues(alpha: 0.12 + 0.08 * math.sin(time * 3 + i)));
        paintDiamond(canvas, spot, 5 + math.sin(time * 2.5 + i) * 1.5, const Color(0xFFFFF1B8));
      }
    }
  }
}

class RainSong extends PositionComponent with HasGameReference<LumenGame>, PuzzlePiece {
  RainSong() : super(position: Vector2.zero(), anchor: Anchor.topLeft) {
    reach = 520;
  }

  static const _songs = <List<int>>[
    [0, 2, 1],
    [1, 3, 0, 2],
    [3, 1, 2, 0, 3],
    [2, 0, 3, 1, 0, 3],
  ];

  static const _spots = <Offset>[
    Offset(-160, 48),
    Offset(-20, 18),
    Offset(90, 55),
    Offset(190, 28),
  ];

  static const _fakeSpots = <Offset>[
    Offset(-90, 38),
    Offset(140, 45),
  ];

  Offset _fakeSpotAt(int index) {
    final base = _fakeSpots[index];
    final slide = math.sin(game.sky.time * (1.0 + round * 0.3) + index * 2.5 + 0.8) * (12 + round * 8);
    return Offset(base.dx + slide, base.dy);
  }

  int round = 0;
  int cursor = 0;
  bool playing = true;
  double beat = 0;
  double grace = 0;
  int? sounding;
  final Set<int> _inside = {};

  List<int> get song => _songs[round];

  double get tempo => 0.58 - round * 0.12;

  Offset _spot(int index) {
    final base = _spots[index];
    final slide = math.sin(game.sky.time * (1.15 + round * 0.35) + index * 1.7) * (16 + round * 10);
    return Offset(base.dx + slide, base.dy);
  }

  @override
  void tryObserve() {
    game.flashHint(playing ? 'Primero escucha. Luego no te marco nada.' : 'Pisa el orden antes de que se te escape.');
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (solved || game.inputLocked) return;
    beat += dt;
    if (playing) {
      final index = beat ~/ tempo;
      if (index >= song.length) {
        playing = false;
        cursor = 0;
        sounding = null;
        beat = 0;
        grace = song.length * 0.85;
        game.flashHint('Tu turno. Rápido.');
        return;
      }
      sounding = song[index.toInt()];
      return;
    }

    grace -= dt;
    if (grace <= 0) {
      _replay('Se te fue el ritmo.');
      return;
    }

    final traveler = game.traveler.position;
    final now = <int>{};
    for (var i = 0; i < _spots.length; i++) {
      final spot = _spot(i);
      if (traveler.distanceTo(Vector2(spot.dx, spot.dy)) < 32) now.add(i);
    }
    for (final entered in now.difference(_inside)) {
      _step(entered);
      break;
    }
    _inside
      ..clear()
      ..addAll(now);
    // Fake puddles cause failure in later rounds
    if (!playing && round >= 2) {
      for (var i = 0; i < _fakeSpots.length; i++) {
        final fake = _fakeSpotAt(i);
        if (traveler.distanceTo(Vector2(fake.dx, fake.dy)) < 28) {
          _replay('¡Ese charco era falso!');
          break;
        }
      }
    }
  }

  void _replay(String message) {
    playing = true;
    cursor = 0;
    beat = 0;
    sounding = null;
    grace = 0;
    game.flashHint(message);
  }

  void _step(int index) {
    if (index == song[cursor]) {
      cursor++;
      sounding = index;
      grace += 0.45;
      game.noteDiscovery();
      if (cursor >= song.length) {
        round++;
        if (round >= _songs.length) {
          solved = true;
          game.flashHint('La lluvia recuerda la canción.');
          game.world.add(SparkBurst(game.traveler.position.clone()));
          return;
        }
        playing = true;
        cursor = 0;
        beat = 0;
        sounding = null;
        game.flashHint('Más rápido ahora.');
      }
    } else {
      _replay('Ese charco no seguía.');
    }
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _roundsSafe; i++) {
      canvas.drawCircle(
        Offset(-40 + i * 14, -8),
        3,
        Paint()..color = i < round ? const Color(0xFFD7F4FF) : const Color(0x55FFFFFF),
      );
    }
    for (var i = 0; i < _spots.length; i++) {
      final spot = _spot(i);
      final hot = sounding == i;
      final rect = Rect.fromCenter(center: spot, width: hot ? 58 : 46, height: hot ? 22 : 16);
      canvas.drawOval(rect, Paint()..color = hot ? const Color(0xFFD7F4FF) : const Color(0xFF7EADC8));
      canvas.drawOval(rect.deflate(4), Paint()..color = const Color(0xFFEAF7FF));
      if (!playing && !solved) {
        final remain = (grace / (song.length * 0.85)).clamp(0.0, 1.0);
        canvas.drawArc(
          Rect.fromCenter(center: spot + const Offset(0, -16), width: 18, height: 18),
          -math.pi / 2,
          remain * math.pi * 2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = const Color(0xCCFFFFFF),
        );
      }
    }
    // Fake puddles (appear from round 3+)
    if (round >= 2) {
      for (var i = 0; i < _fakeSpots.length; i++) {
        final fake = _fakeSpotAt(i);
        final rect = Rect.fromCenter(center: fake, width: 42, height: 14);
        canvas.drawOval(rect, Paint()..color = const Color(0xFF687A8C));
        canvas.drawOval(rect.deflate(4), Paint()..color = const Color(0xFF8B9DAC));
      }
    }
  }

  int get _roundsSafe => _songs.length;
}

class DreamCrossing extends PositionComponent with HasGameReference<LumenGame>, PuzzlePiece {
  DreamCrossing() : super(position: Vector2.zero(), anchor: Anchor.topLeft) {
    reach = 560;
  }

  static const _islands = <double>[-220, -70, 90, 240, 380];
  static const _openFor = <double>[1.65, 1.22, 0.92, 0.68];
  final open = [false, false, false, false];
  int unlocked = 1;
  double bridgeLife = 0;
  double bridgeMax = 1;

  @override
  void onMount() {
    super.onMount();
    _applyBounds();
  }

  @override
  void tryObserve() {
    if (solved) return;
    final traveler = game.traveler.position;
    final index = unlocked - 1;
    if (index < 0 || index >= open.length) return;
    if (open[index]) {
      game.flashHint('¡Corre! El puente ya se está cerrando.');
      return;
    }
    final bridgeX = (_islands[index] + _islands[index + 1]) / 2;
    if ((traveler.x - bridgeX).abs() > 86) {
      game.flashHint('Ponte en el borde, observa y cruza de un impulso.');
      return;
    }
    open[index] = true;
    bridgeMax = _openFor[index];
    bridgeLife = bridgeMax;
    game.noteDiscovery();
    game.flashHint('¡Cruza ahora!');
    game.world.add(SparkBurst(Vector2(bridgeX, 28)));
    _applyBounds();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.inputLocked || solved) return;
    final index = unlocked - 1;
    if (index >= 0 && index < open.length && open[index]) {
      bridgeLife -= dt;
      if (bridgeLife <= 0) _slam(index);
    }
    final x = game.traveler.position.x;
    if (unlocked < _islands.length && open[unlocked - 1] && x > _islands[unlocked] - 18) {
      open[unlocked - 1] = false;
      bridgeLife = 0;
      unlocked++;
      if (unlocked == _islands.length) {
        solved = true;
        game.flashHint('Llegaste. El camino no esperaba.');
      }
    }
    _applyBounds();
  }

  void _slam(int index) {
    open[index] = false;
    bridgeLife = 0;
    final left = _islands[index];
    final right = _islands[index + 1];
    final x = game.traveler.position.x;
    if (x > left + 36 && x < right - 16) {
      game.traveler.position.x = left;
      game.flashHint('El puente se cierra y te devuelve.');
    }
    _applyBounds();
  }

  void _applyBounds() {
    final last = unlocked - 1;
    var right = _islands[last] + 46;
    if (last < open.length && open[last]) {
      right = _islands[last + 1] + 46;
    }
    game.traveler.bounds = Rect.fromLTRB(_islands.first - 50, -48, right, 86);
  }

  @override
  void render(Canvas canvas) {
    for (var i = 0; i < _islands.length; i++) {
      if (i >= unlocked && !(i == unlocked && unlocked > 0 && open[unlocked - 1])) {
        paintDiamond(canvas, Offset(_islands[i], 36), 18, const Color(0x22E6DEF8));
        continue;
      }
      _island(canvas, Offset(_islands[i], 48));
    }
    for (var i = 0; i < open.length; i++) {
      final x = (_islands[i] + _islands[i + 1]) / 2;
      final visible = i < unlocked;
      if (!visible) continue;
      final life = open[i] ? (bridgeLife / bridgeMax).clamp(0.0, 1.0) : 0.0;
      canvas.save();
      canvas.translate(x, 36);
      canvas.rotate(open[i] ? 0 : -math.pi / 2);
      final rect = RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -5, 68, 10), const Radius.circular(5));
      final color = open[i]
          ? Color.lerp(const Color(0xFFE7A0B4), const Color(0xFFF7F1FF), life)!
          : const Color(0xFFB7A6DC);
      canvas.drawRRect(rect, Paint()..color = color);
      canvas.restore();
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 62), width: 40, height: 8),
        Paint()..color = const Color(0x33000000),
      );
    }
  }

  void _island(Canvas canvas, Offset base) {
    paintDiamond(canvas, base + const Offset(0, -16), 28, const Color(0xFFE7DEF8));
    paintDiamond(canvas, base + const Offset(0, -16), 16, const Color(0xFFF8F4FF));
    canvas.drawOval(
      Rect.fromCenter(center: base + const Offset(0, 18), width: 54, height: 10),
      Paint()..color = const Color(0x33000000),
    );
  }
}
