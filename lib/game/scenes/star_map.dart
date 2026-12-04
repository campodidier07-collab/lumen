import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../data/world.dart';
import '../lumen_game.dart';
import '../paint/pretty_planet.dart';

class StarMap extends Component with HasGameReference<LumenGame> {
  @override
  Future<void> onLoad() async {
    for (final planet in planetCatalog) {
      await add(MapPlanet(planet));
    }
    for (var i = 0; i < 3; i++) {
      await add(WindGuide(i));
    }
  }

  MapPlanet? nearest(Vector2 at, double range) {
    MapPlanet? best;
    var bestDistance = range;
    for (final planet in children.whereType<MapPlanet>()) {
      final distance = planet.position.distanceTo(at);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = planet;
      }
    }
    return best;
  }

  double _shootingTimer = 12;
  double _cometTimer = 45;
  static final _rng = math.Random();

  @override
  void update(double dt) {
    super.update(dt);
    _shootingTimer -= dt;
    if (_shootingTimer <= 0) {
      _shootingTimer = 30 + _rng.nextDouble() * 15;
      _tryShootingStar();
    }
    _cometTimer -= dt;
    if (_cometTimer <= 0) {
      _cometTimer = 80 + _rng.nextDouble() * 40;
      add(MapComet());
    }
  }

  void _tryShootingStar() {
    for (var i = 0; i < 5; i++) {
      final id = 'sky-$i';
      if (!game.journey.data.foundStar(id)) {
        add(MapShootingStar(id));
        return;
      }
    }
  }
}

class MapPlanet extends PositionComponent with HasGameReference<LumenGame> {
  MapPlanet(this.def) : super(position: Vector2(def.x, def.y), size: Vector2.all(132), anchor: Anchor.center);

  final PlanetDef def;
  final Vector2 _home = Vector2.zero();
  late final TextComponent _label;
  double _time = 0;

  @override
  Future<void> onLoad() async {
    _home.setFrom(position);
    _label = TextComponent(
      text: def.shortName,
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, size.y + 4),
      textRenderer: TextPaint(
        style: const TextStyle(color: Color(0xFFF7F1E6), fontSize: 13, fontWeight: FontWeight.w300),
      ),
    );
    await add(_label);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (!game.journey.data.reducedMotion) {
      position.y = _home.y + math.sin(_time * 0.8 + def.x) * 8;
    }
    final open = game.journey.data.canEnter(def.id);
    final remembered = game.journey.data.remembers(def.id);
    final next = open ? (remembered ? def.shortName : '${def.shortName} · ${def.teaching}') : '${def.shortName} · ${def.lightRequired} luz';
    if (_label.text != next) _label.text = next;
  }

  @override
  void render(Canvas canvas) {
    final open = game.journey.data.canEnter(def.id);
    final center = Offset(size.x / 2, size.y / 2);
    paintPrettyPlanet(
      canvas,
      center,
      size.x / 2 - 18,
      def,
      time: _time,
      open: open,
      remembered: game.journey.data.remembers(def.id),
    );
    // Orbital sparkles for remembered planets
    if (game.journey.data.remembers(def.id)) {
      final orbitR = size.x / 2 - 6;
      for (var i = 0; i < 3; i++) {
        final a = _time * (0.7 + i * 0.25) + i * 2.1;
        canvas.drawCircle(
          center + Offset(math.cos(a) * orbitR, math.sin(a) * (orbitR * 0.38)),
          1.8,
          Paint()..color = def.glow.withValues(alpha: 0.55),
        );
      }
    }
  }
}

class WindGuide extends PositionComponent with HasGameReference<LumenGame> {
  WindGuide(this.slot) : super(size: Vector2.all(16), anchor: Anchor.center);

  final int slot;
  final Vector2 _pos = Vector2.zero();
  bool _ready = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.inputLocked) return;
    final planet = game.journey.data.guidePlanet;
    final traveler = game.traveler.position;
    final Vector2 aim;
    if (planet == null) {
      final angle = game.sky.time * 0.6 + slot * 2.1;
      aim = traveler + Vector2(math.cos(angle), math.sin(angle)) * (60 + slot * 14);
    } else {
      final delta = Vector2(planet.x, planet.y) - traveler;
      aim = delta.length < 12 ? Vector2(planet.x, planet.y) : traveler + delta.normalized() * (72 + slot * 16);
    }
    if (!_ready) {
      _pos.setFrom(aim);
      _ready = true;
    } else {
      final follow = 1 - math.exp(-dt * 2.4);
      _pos.x += (aim.x - _pos.x) * follow;
      _pos.y += (aim.y - _pos.y) * follow;
    }
    position.setFrom(_pos);
  }

  @override
  void render(Canvas canvas) {
    final flap = game.journey.data.reducedMotion ? 5.0 : 5 + math.sin(game.sky.time * 8 + slot) * 2;
    final wing = Paint()..color = const Color(0xFFD7ECFF);
    canvas.drawOval(Rect.fromCenter(center: Offset(4, 8), width: flap, height: 8), wing);
    canvas.drawOval(Rect.fromCenter(center: Offset(12, 8), width: flap, height: 8), wing);
    canvas.drawCircle(const Offset(8, 8), 1.5, Paint()..color = const Color(0xFFFFF4C8));
  }
}

class MapShootingStar extends PositionComponent with HasGameReference<LumenGame> {
  MapShootingStar(this.starId) : super(size: Vector2.all(20), anchor: Anchor.center, priority: 6);

  final String starId;
  static final _rng = math.Random();
  double life = 0;
  double maxLife = 0;
  late final Vector2 vel;
  bool _taken = false;

  @override
  void onMount() {
    super.onMount();
    position = Vector2(
      -400 + _rng.nextDouble() * 200,
      -300 - _rng.nextDouble() * 80,
    );
    vel = Vector2(
      100 + _rng.nextDouble() * 80,
      80 + _rng.nextDouble() * 60,
    );
    maxLife = 4.5 + _rng.nextDouble() * 2;
    life = maxLife;
  }

  @override
  void update(double dt) {
    super.update(dt);
    life -= dt;
    position.addScaled(vel, dt);
    if (life <= 0 || position.x > 500 || position.y > 400) {
      removeFromParent();
      return;
    }
    if (!_taken && game.traveler.position.distanceTo(position) < 36) {
      _taken = true;
      game.collectStar(starId);
      game.flashHint('¡Estrella fugaz atrapada!');
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final a = (life / maxLife).clamp(0.0, 1.0);
    // Trail
    for (var i = 0; i < 8; i++) {
      final t = i / 8;
      canvas.drawCircle(
        Offset(-vel.x * t * 0.015, -vel.y * t * 0.015),
        2.6 - t * 2,
        Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: a * (1 - t) * 0.5),
      );
    }
    // Core
    canvas.drawCircle(Offset.zero, 3.5, Paint()..color = const Color(0xFFFFF6D8).withValues(alpha: a * 0.9));
    canvas.drawCircle(Offset.zero, 1.6, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: a * 0.7));
  }
}

class MapComet extends PositionComponent with HasGameReference<LumenGame> {
  MapComet() : super(size: Vector2.all(12), anchor: Anchor.center, priority: 4);

  double life = 12;

  @override
  void onMount() {
    super.onMount();
    position = Vector2(-480, -200 + math.Random().nextDouble() * 100);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x += 48 * dt;
    position.y += 12 * dt;
    life -= dt;
    if (life <= 0 || position.x > 500) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final a = (life / 12).clamp(0.0, 1.0);
    // Tail
    for (var i = 0; i < 12; i++) {
      final t = i / 12;
      canvas.drawCircle(
        Offset(-t * 40, -t * 10),
        3.5 - t * 2.5,
        Paint()..color = const Color(0xFFE8D6FF).withValues(alpha: a * (1 - t) * 0.3),
      );
    }
    // Head glow
    canvas.drawCircle(Offset.zero, 6, Paint()..color = const Color(0xFFF4ECFF).withValues(alpha: a * 0.2));
    canvas.drawCircle(Offset.zero, 3, Paint()..color = const Color(0xFFFFF6E8).withValues(alpha: a * 0.8));
  }
}

