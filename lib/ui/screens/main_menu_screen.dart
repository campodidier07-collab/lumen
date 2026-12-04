import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/paint/cast.dart';
import '../../state/journey.dart';
import '../widgets/night_background.dart';
import 'collection_screen.dart';
import 'journey_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final started = ref.watch(journeyProvider).started;
    final theme = Theme.of(context);

    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                children: [
                  const _Moon(),
                  const SizedBox(height: 10),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _MenuStar(),
                      SizedBox(width: 14),
                      _MenuStar(big: true),
                      SizedBox(width: 14),
                      _MenuStar(),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text('Echoes', style: theme.textTheme.displayLarge),
                  const SizedBox(height: 6),
                  Text(
                    'of the Little Prince',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Colors.white70,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _CastPreview(),
                  const SizedBox(height: 16),
                  _MenuButton(
                    text: 'Continuar',
                    onPressed: started ? () => _open(context, const JourneyScreen()) : null,
                  ),
                  _MenuButton(
                    text: 'Nuevo viaje',
                    onPressed: () {
                      ref.read(journeyProvider.notifier).startNew();
                      _open(context, const JourneyScreen(showIntro: true));
                    },
                  ),
                  _MenuButton(
                    text: 'Colección',
                    onPressed: () => _open(context, const CollectionScreen()),
                  ),
                  _MenuButton(
                    text: 'Configuración',
                    onPressed: () => _open(context, const SettingsScreen()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 900),
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: TextButton(onPressed: onPressed, child: Text(text)),
    );
  }
}

class _CastPreview extends StatefulWidget {
  const _CastPreview();

  @override
  State<_CastPreview> createState() => _CastPreviewState();
}

class _CastPreviewState extends State<_CastPreview> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      width: 300,
      child: AnimatedBuilder(
        animation: _clock,
        builder: (context, child) => CustomPaint(painter: _CastPainter(_clock.value * 6)),
      ),
    );
  }
}

class _CastPainter extends CustomPainter {
  _CastPainter(this.time);

  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final blink = (time % 3.4) < 0.12;
    canvas.save();
    canvas.translate(size.width * 0.22, size.height * 0.58);
    paintRoseSpirit(canvas, time: time, blink: blink, look: 0.6);
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.64);
    canvas.scale(1.25);
    paintLittlePrince(
      canvas,
      time: time,
      gait: 0.15,
      blink: blink,
      roseTint: false,
      longScarf: true,
      hat: false,
      reduced: false,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(size.width * 0.8, size.height * 0.66);
    paintFox(canvas, time: time, blink: blink, happy: true, confused: false);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CastPainter oldDelegate) => oldDelegate.time != time;
}

class _Moon extends StatelessWidget {
  const _Moon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF4E4BC),
        boxShadow: [
          BoxShadow(color: const Color(0xFFF4E4BC).withValues(alpha: 0.45), blurRadius: 28, spreadRadius: 2),
        ],
      ),
    );
  }
}

class _MenuStar extends StatelessWidget {
  const _MenuStar({this.big = false});

  final bool big;

  @override
  Widget build(BuildContext context) {
    final size = big ? 8.0 : 5.0;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFF6E29A)),
    );
  }
}
