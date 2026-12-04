import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/journey.dart';
import '../widgets/night_background.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(journeyProvider);
    final notifier = ref.read(journeyProvider.notifier);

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
              const Text('Configuración', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w300, letterSpacing: 1.4)),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Música del cielo'),
                subtitle: const Text('Si caminas, pájaros. Si encuentras algo, entra el piano.'),
                value: data.music,
                onChanged: notifier.setMusic,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Movimiento reducido'),
                subtitle: const Text('Menos balanceo. El día y la noche siguen su curso.'),
                value: data.reducedMotion,
                onChanged: notifier.setMotion,
              ),
              const SizedBox(height: 28),
              const Text('Cómo viajar', style: TextStyle(letterSpacing: 2, color: Color(0xFFF3D48A))),
              const SizedBox(height: 10),
              const Text(
                'El mando está abajo a la izquierda. También sirven las flechas o WASD. '
                'Shift, o un empujón fuerte del mando, da un impulso.\n\n'
                'Aterrizar te deja en un planeta.\n\n'
                'Rosas: el viento arrastra los pétalos. Atrápalos y entrégalos antes de que se marchiten.\n'
                'Zorro: memoriza el baile y repítelo antes de que se acabe el tiempo.\n'
                'Tiempo: persigue la estrella que palpita. Si tardas, la figura se apaga.\n'
                'Lluvia: los charcos se mueven y cada canción va más rápido.\n'
                'Sueños: el puente se cierra. Cruza de un impulso.\n\n'
                'No hay enemigos. La luz que juntas abre el siguiente mundo.',
                style: TextStyle(height: 1.45, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
