import 'package:flutter/material.dart';

enum PlanetId { roses, fox, time, rain, dreams }

class SpokenLine {
  const SpokenLine(this.kicker, this.text);

  final String kicker;
  final String text;
}

const introLine = SpokenLine(
  'Despertar',
  'Despiertas sin recordar quién eres. En la mano, solo una estrella azul.',
);

const finaleLine = SpokenLine(
  'El cielo',
  'No recuperaste un nombre. Reconociste la luz que ya eras.',
);

const starsInSky = 15;

class PlanetDef {
  const PlanetDef({
    required this.id,
    required this.name,
    required this.shortName,
    required this.teaching,
    required this.phrase,
    required this.hint,
    required this.lightRequired,
    required this.core,
    required this.glow,
    required this.ground,
    required this.x,
    required this.y,
    this.ring = false,
  });

  final PlanetId id;
  final String name;
  final String shortName;
  final String teaching;
  final String phrase;
  final String hint;
  final int lightRequired;
  final Color core;
  final Color glow;
  final Color ground;
  final double x;
  final double y;
  final bool ring;
}

const planetCatalog = <PlanetDef>[
  PlanetDef(
    id: PlanetId.roses,
    name: 'Planeta de las Rosas',
    shortName: 'Rosas',
    teaching: 'Amor',
    phrase: 'Quien cuida una flor que no le pertenece empieza a entender el amor.',
    hint: 'El viento se lleva los pétalos. Atrápalos en el aire y entrégalos antes de que se marchiten.',
    lightRequired: 0,
    core: Color(0xFFE892A4),
    glow: Color(0xFFFFD0DC),
    ground: Color(0xFFD9A3B0),
    x: -190,
    y: 70,
  ),
  PlanetDef(
    id: PlanetId.fox,
    name: 'Planeta del Zorro',
    shortName: 'Zorro',
    teaching: 'Amistad',
    phrase: 'La amistad llega cuando dejas de correr hacia ella.',
    hint: 'Memoriza el baile y repítelo a tiempo: arriba, abajo, izquierda, derecha o quieto.',
    lightRequired: 3,
    core: Color(0xFFF0A56A),
    glow: Color(0xFFFFD7B0),
    ground: Color(0xFFE2C09A),
    x: 180,
    y: -100,
  ),
  PlanetDef(
    id: PlanetId.time,
    name: 'Planeta del Tiempo',
    shortName: 'Tiempo',
    teaching: 'Tiempo',
    phrase: 'La última luz solo vuelve si te quedas a esperar la noche.',
    hint: 'Persigue la estrella que palpita. Si tardas, se apaga. La última solo abre un instante.',
    lightRequired: 6,
    core: Color(0xFFE6D48A),
    glow: Color(0xFFFFF1C2),
    ground: Color(0xFFD4CBAE),
    x: 10,
    y: 210,
    ring: true,
  ),
  PlanetDef(
    id: PlanetId.rain,
    name: 'Planeta de la Lluvia',
    shortName: 'Lluvia',
    teaching: 'Calma',
    phrase: 'El agua no esconde el cielo: lo sostiene un instante más.',
    hint: 'Memoriza la canción. Los charcos se mueven y el ritmo se acelera.',
    lightRequired: 9,
    core: Color(0xFF8FB4D8),
    glow: Color(0xFFD5E8F8),
    ground: Color(0xFFB7C9D4),
    x: -240,
    y: -190,
  ),
  PlanetDef(
    id: PlanetId.dreams,
    name: 'Planeta de los Sueños',
    shortName: 'Sueños',
    teaching: 'Asombro',
    phrase: 'El camino no estaba escondido. Esperaba a que lo miraras.',
    hint: 'Observa el puente y cruza corriendo: se cierra enseguida. Shift da un impulso.',
    lightRequired: 12,
    core: Color(0xFFC2B0E4),
    glow: Color(0xFFE6DEF8),
    ground: Color(0xFFCFC6E2),
    x: 260,
    y: 150,
  ),
];

PlanetDef defOf(PlanetId id) => planetCatalog.firstWhere((planet) => planet.id == id);

class CosmeticDef {
  const CosmeticDef(this.id, this.name, this.light);

  final String id;
  final String name;
  final int light;
}

const cosmetics = <CosmeticDef>[
  CosmeticDef('capa', 'Capa de alba', 0),
  CosmeticDef('bufanda', 'Bufanda de oro', 3),
  CosmeticDef('rosa', 'Tinte de rosa', 6),
  CosmeticDef('sombrero', 'Sombrero de viajero', 9),
  CosmeticDef('luciernaga', 'Luciérnaga', 12),
  CosmeticDef('estela', 'Estela de estrellas', 15),
];

CosmeticDef cosmeticById(String id) => cosmetics.firstWhere((item) => item.id == id);
