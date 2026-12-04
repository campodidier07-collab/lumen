import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/world.dart';
import '../../state/journey.dart';
import '../widgets/night_background.dart';

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(journeyProvider);
    final achievements = <(String, bool)>[
      ('Encontrar todas las estrellas', data.stars.length >= starsInSky),
      ('Hacer florecer el jardín', data.remembers(PlanetId.roses)),
      ('Encontrar al zorro', data.remembers(PlanetId.fox)),
      ('Descubrir todos los recuerdos', data.memories.length >= planetCatalog.length),
      ('Completar el cielo', data.memories.length >= planetCatalog.length && data.stars.length >= starsInSky),
      ('Atrapar una estrella fugaz', data.stars.any((s) => s.startsWith('sky-'))),
      ('Vestir todo el guardarropa', cosmetics.every((c) => data.wears(c.id))),
      ('Escuchar la lluvia', data.remembers(PlanetId.rain)),
      ('Soñar despierto', data.remembers(PlanetId.dreams)),
    ];

    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Volver')),
              ),
              const Text('Colección', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: 2)),
              const SizedBox(height: 6),
              Text(
                '${data.light} de luz · ${data.stars.length}/$starsInSky estrellas · ${data.memories.length}/${planetCatalog.length} recuerdos',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 28),
              const _Heading('Recuerdos'),
              for (final planet in planetCatalog)
                _Card(
                  title: planet.name,
                  body: data.remembers(planet.id) ? planet.phrase : 'Este planeta aún guarda silencio.',
                  open: data.remembers(planet.id),
                ),
              const SizedBox(height: 18),
              const _Heading('Aspecto'),
              for (final item in cosmetics)
                _Card(
                  title: item.name,
                  body: data.owns(item.id)
                      ? (data.wears(item.id) ? 'Puesto en el viaje.' : 'En el baúl.')
                      : 'Se abre con ${item.light} de luz.',
                  open: data.owns(item.id),
                  action: data.owns(item.id)
                      ? TextButton(
                          onPressed: () => ref.read(journeyProvider.notifier).toggleWear(item.id),
                          child: Text(data.wears(item.id) ? 'Quitar' : 'Ponértelo'),
                        )
                      : null,
                ),
              const SizedBox(height: 18),
              const _Heading('Logros'),
              for (final achievement in achievements)
                _Card(
                  title: achievement.$1,
                  body: achievement.$2 ? 'Ya es parte de tu cielo.' : 'Todavía no.',
                  open: achievement.$2,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.accentGold, letterSpacing: 2.5, fontSize: 13),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.body, required this.open, this.action});

  final String title;
  final String body;
  final bool open;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0x331C1830),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: open ? const Color(0x55F3D48A) : const Color(0x22FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: open ? AppTheme.textLight : Colors.white38, fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              color: open ? Colors.white70 : Colors.white38,
              fontStyle: open ? FontStyle.italic : FontStyle.normal,
              height: 1.35,
            ),
          ),
          if (action != null) Align(alignment: Alignment.centerRight, child: action),
        ],
      ),
    );
  }
}
