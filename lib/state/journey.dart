import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/world.dart';

final prefsProvider = Provider<SharedPreferences>((ref) {
  throw StateError('SharedPreferences no fue inicializado');
});

final journeyProvider = NotifierProvider<JourneyNotifier, JourneyData>(JourneyNotifier.new);

class JourneyData {
  const JourneyData({
    this.light = 0,
    this.memories = const {},
    this.stars = const {},
    this.equipped = const {'capa'},
    this.started = false,
    this.music = true,
    this.reducedMotion = false,
    this.finaleSeen = false,
  });

  final int light;
  final Set<String> memories;
  final Set<String> stars;
  final Set<String> equipped;
  final bool started;
  final bool music;
  final bool reducedMotion;
  final bool finaleSeen;

  bool canEnter(PlanetId id) => light >= defOf(id).lightRequired;

  bool remembers(PlanetId id) => memories.contains(id.name);

  bool foundStar(String id) => stars.contains(id);

  bool wears(String id) => equipped.contains(id);

  bool owns(String id) => light >= cosmeticById(id).light;

  PlanetDef? get guidePlanet {
    for (final planet in planetCatalog) {
      if (!remembers(planet.id) && canEnter(planet.id)) return planet;
    }
    for (final planet in planetCatalog) {
      if (!canEnter(planet.id)) return planet;
    }
    return null;
  }

  factory JourneyData.load(SharedPreferences prefs) {
    final equipped = prefs.getStringList(_Keys.equipped);
    return JourneyData(
      light: prefs.getInt(_Keys.light) ?? 0,
      memories: (prefs.getStringList(_Keys.memories) ?? const <String>[]).toSet(),
      stars: (prefs.getStringList(_Keys.stars) ?? const <String>[]).toSet(),
      equipped: equipped == null ? const {'capa'} : equipped.toSet(),
      started: prefs.getBool(_Keys.started) ?? false,
      music: prefs.getBool(_Keys.music) ?? true,
      reducedMotion: prefs.getBool(_Keys.motion) ?? false,
      finaleSeen: prefs.getBool(_Keys.finale) ?? false,
    );
  }

  JourneyData copyWith({
    int? light,
    Set<String>? memories,
    Set<String>? stars,
    Set<String>? equipped,
    bool? started,
    bool? music,
    bool? reducedMotion,
    bool? finaleSeen,
  }) {
    return JourneyData(
      light: light ?? this.light,
      memories: memories ?? this.memories,
      stars: stars ?? this.stars,
      equipped: equipped ?? this.equipped,
      started: started ?? this.started,
      music: music ?? this.music,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      finaleSeen: finaleSeen ?? this.finaleSeen,
    );
  }
}

class JourneyNotifier extends Notifier<JourneyData> {
  @override
  JourneyData build() => JourneyData.load(ref.read(prefsProvider));

  JourneyData get data => state;

  void startNew() {
    state = JourneyData(
      started: true,
      equipped: const {'capa'},
      music: state.music,
      reducedMotion: state.reducedMotion,
    );
    unawaited(_save());
  }

  bool collectStar(String id) {
    if (state.stars.contains(id)) return false;
    state = state.copyWith(light: state.light + 1, stars: {...state.stars, id});
    unawaited(_save());
    return true;
  }

  /// Devuelve true solo la primera vez que ese recuerdo entra en el cielo.
  bool remember(PlanetId id) {
    if (state.remembers(id)) return false;
    state = state.copyWith(
      light: state.light + 2,
      memories: {...state.memories, id.name},
    );
    unawaited(_save());
    return true;
  }

  void toggleWear(String id) {
    if (!state.owns(id)) return;
    final next = {...state.equipped};
    if (!next.add(id)) next.remove(id);
    state = state.copyWith(equipped: next);
    unawaited(_save());
  }

  void setMusic(bool value) {
    state = state.copyWith(music: value);
    unawaited(_save());
  }

  void setMotion(bool reduced) {
    state = state.copyWith(reducedMotion: reduced);
    unawaited(_save());
  }

  void seeFinale() {
    if (state.finaleSeen) return;
    state = state.copyWith(finaleSeen: true);
    unawaited(_save());
  }

  Future<void> _save() async {
    final prefs = ref.read(prefsProvider);
    final snapshot = state;
    await prefs.setInt(_Keys.light, snapshot.light);
    await prefs.setStringList(_Keys.memories, snapshot.memories.toList());
    await prefs.setStringList(_Keys.stars, snapshot.stars.toList());
    await prefs.setStringList(_Keys.equipped, snapshot.equipped.toList());
    await prefs.setBool(_Keys.started, snapshot.started);
    await prefs.setBool(_Keys.music, snapshot.music);
    await prefs.setBool(_Keys.motion, snapshot.reducedMotion);
    await prefs.setBool(_Keys.finale, snapshot.finaleSeen);
  }
}

class _Keys {
  static const light = 'lumen.light';
  static const memories = 'lumen.memories';
  static const stars = 'lumen.stars';
  static const equipped = 'lumen.equipped';
  static const started = 'lumen.started';
  static const music = 'lumen.music';
  static const motion = 'lumen.motion';
  static const finale = 'lumen.finale';
}
