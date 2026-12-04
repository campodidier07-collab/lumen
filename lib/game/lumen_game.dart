import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/world.dart';
import '../state/journey.dart';
import 'components/particle_system.dart';
import 'components/sky_backdrop.dart';
import 'components/traveler.dart';
import 'scenes/planet_scene.dart';
import 'scenes/star_map.dart';

class LumenGame extends FlameGame with HasCollisionDetection, KeyboardEvents {
  LumenGame({required this.journey, bool showIntro = false})
      : line = ValueNotifier<SpokenLine?>(showIntro ? introLine : null);

  final JourneyNotifier journey;
  final ValueNotifier<SpokenLine?> line;
  final keys = <LogicalKeyboardKey>{};

  late final SkyBackdrop sky;
  late final JoystickComponent joystick;
  late final Traveler traveler;

  PlanetScene? planet;
  RainVeil? rain;
  bool inPlanet = false;
  bool pendingFinale = false;
  String hint = 'Vuela hacia un planeta. Acércate y aterriza.';
  double _hintLock = 0;
  double _discovery = 99;
  double _shakeTime = 0;
  double _shakeDuration = 0;
  double _shakeIntensity = 0;
  final Vector2 _mapSpot = Vector2(-30, 150);

  bool get inputLocked => line.value != null;

  @override
  Color backgroundColor() => const Color(0xFF141226);

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    keys
      ..clear()
      ..addAll(keysPressed);
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
      observe();
    }
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.shiftLeft || event.logicalKey == LogicalKeyboardKey.shiftRight)) {
      if (isLoaded) traveler.tryDash();
    }
    return KeyEventResult.handled;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.center;
    sky = SkyBackdrop();
    camera.backdrop.add(sky);

    joystick = JoystickComponent(
      knob: CircleComponent(radius: 16, paint: Paint()..color = const Color(0xCCFFF1C2)),
      background: CircleComponent(radius: 38, paint: Paint()..color = const Color(0x33241C33)),
      margin: const EdgeInsets.only(left: 28, bottom: 28),
      priority: 30,
    );
    camera.viewport.add(joystick);

    traveler = Traveler();
    world.add(traveler);
    await showMap();
  }

  Future<void> showMap() async {
    _strip();
    inPlanet = false;
    world.add(StarMap());
    traveler.position = _mapSpot;
    traveler.bounds = const Rect.fromLTRB(-460, -340, 460, 360);
    traveler.speed = 220;
    camera.viewfinder.zoom = 0.78;
    camera.follow(traveler, snap: true);
    hint = 'Vuela hacia un planeta. Acércate y aterriza.';
  }

  Future<void> enterPlanet(PlanetId id) async {
    if (!journey.data.canEnter(id)) {
      flashHint('Aún no tienes luz suficiente.');
      return;
    }
    if (line.value != null) return;
    _mapSpot.setFrom(traveler.position);
    _strip();
    inPlanet = true;
    final def = defOf(id);
    planet = PlanetScene(def);
    world.add(planet!);
    traveler.position = id == PlanetId.dreams ? Vector2(-220, 24) : Vector2(-200, 28);
    traveler.bounds = const Rect.fromLTRB(-280, -36, 280, 86);
    traveler.speed = 178;
    camera.viewfinder.zoom = 1.12;
    camera.follow(traveler, snap: true);
    if (id == PlanetId.rain) {
      rain = RainVeil()..priority = 8;
      camera.viewport.add(rain!);
    }
    hint = def.hint;
  }

  void _strip() {
    rain?.removeFromParent();
    rain = null;
    planet = null;
    for (final child in world.children.toList()) {
      if (child != traveler) child.removeFromParent();
    }
  }

  void observe() {
    if (!isLoaded) return;
    if (line.value != null) {
      dismissLine();
      return;
    }
    if (!inPlanet) {
      land();
      return;
    }
    planet?.observe(traveler.position);
  }

  void land() {
    if (!isLoaded || inPlanet || line.value != null) return;
    final map = world.children.whereType<StarMap>().firstOrNull;
    final near = map?.nearest(traveler.position, 168);
    if (near == null) {
      flashHint('Acércate un poco más a un planeta.');
      return;
    }
    unawaited(enterPlanet(near.def.id));
  }

  void collectStar(String id) {
    if (!journey.collectStar(id)) return;
    noteDiscovery();
    flashHint('Una estrella vuelve a tu mano.');
    if (isLoaded) {
      world.add(ParticleBurst(traveler.position.clone(), count: 12));
    }
  }

  void onPlanetSolved(PlanetDef def) {
    final fresh = journey.remember(def.id);
    noteDiscovery();
    final skyComplete = journey.data.memories.length >= planetCatalog.length;
    pendingFinale = fresh && skyComplete && !journey.data.finaleSeen;
    line.value = SpokenLine(def.teaching, def.phrase);
    if (fresh) {
      shake(intensity: 5, duration: 0.4);
      flash(color: def.glow);
      world.add(ParticleBurst(
        traveler.position.clone(),
        count: 32,
        baseColor: def.glow,
        accentColor: def.core,
        speed: 160,
        maxLife: 1.0,
      ));
    }
  }

  void dismissLine() {
    if (line.value == null) return;
    if (pendingFinale) {
      pendingFinale = false;
      journey.seeFinale();
      line.value = finaleLine;
      return;
    }
    line.value = null;
  }

  void noteDiscovery() => _discovery = 0;

  void flashHint(String text) {
    hint = text;
    _hintLock = 3.2;
  }

  void shake({double intensity = 4, double duration = 0.3}) {
    _shakeIntensity = intensity;
    _shakeDuration = duration;
    _shakeTime = duration;
  }

  void flash({Color color = const Color(0xFFFFF6D8)}) {
    camera.viewport.add(ScreenFlash(color: color));
  }

  String get mood {
    if (!journey.data.music) return 'silencio';
    if (_discovery < 3) return 'piano';
    if (_discovery < 7) return 'violines';
    if (_discovery < 12) return 'coro';
    if (inPlanet && planet?.def.id == PlanetId.rain && traveler.gait < 0.08) return 'agua';
    if (traveler.gait < 0.08) return 'viento';
    return 'pájaros';
  }

  String get placeTitle {
    if (!inPlanet) return 'El cielo';
    return planet?.def.name ?? 'El cielo';
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_hintLock > 0) _hintLock -= dt;
    _discovery += dt;
    if (_hintLock <= 0) {
      hint = inPlanet ? (planet?.def.hint ?? hint) : 'Vuela hacia un planeta. Acércate y aterriza.';
    }
    // Camera shake
    if (_shakeTime > 0) {
      _shakeTime -= dt;
      final t = (_shakeTime / _shakeDuration).clamp(0.0, 1.0);
      final offset = math.sin(_shakeTime * 42) * _shakeIntensity * t;
      camera.viewfinder.position += Vector2(offset * 0.7, offset);
    }
    // Gentle gravity pull toward planets in star map
    if (!inPlanet && !inputLocked && isLoaded) {
      for (final p in planetCatalog) {
        final target = Vector2(p.x, p.y);
        final delta = target - traveler.position;
        final dist = delta.length;
        if (dist < 180 && dist > 28) {
          final pull = 18 * (1 - dist / 180);
          traveler.position.addScaled(delta.normalized(), pull * dt);
        }
      }
    }
  }
}
