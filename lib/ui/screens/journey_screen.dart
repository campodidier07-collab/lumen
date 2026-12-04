import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../data/world.dart';
import '../../game/lumen_game.dart';
import '../../state/journey.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key, this.showIntro = false});

  final bool showIntro;

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> with SingleTickerProviderStateMixin {
  late final LumenGame game;
  late final Ticker _ticker;
  SpokenLine? line;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    game = LumenGame(journey: ref.read(journeyProvider.notifier), showIntro: widget.showIntro);
    line = game.line.value;
    game.line.addListener(_onLine);
    _ticker = createTicker(_onTick)..start();
  }

  void _onLine() {
    if (!mounted) return;
    setState(() => line = game.line.value);
  }

  void _onTick(Duration elapsed) {
    if (elapsed - _last < const Duration(milliseconds: 200)) return;
    _last = elapsed;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    game.line.removeListener(_onLine);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(journeyProvider);
    final ready = game.isLoaded;
    final skyName = ready ? game.sky.phaseName : 'noche';
    final mood = ready ? game.mood : 'viento';

    return PopScope(
      canPop: line == null && !game.inPlanet,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (line != null) {
          game.dismissLine();
          return;
        }
        if (game.inPlanet) unawaited(game.showMap());
      },
      child: Scaffold(
        body: Stack(
          children: [
            GameWidget(
              game: game,
              loadingBuilder: (_) => const ColoredBox(color: AppTheme.darkSpace),
              backgroundBuilder: (_) => const ColoredBox(color: AppTheme.darkSpace),
            ),
            ExcludeFocus(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              if (!game.isLoaded) return;
                              if (game.inPlanet) {
                                unawaited(game.showMap());
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Text(game.inPlanet ? 'El cielo' : 'Menú'),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  game.placeTitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16, letterSpacing: 1.2, fontWeight: FontWeight.w300),
                                ),
                                Text(
                                  '$skyName · $mood',
                                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'luz ${data.light}',
                            style: const TextStyle(color: AppTheme.accentGold, letterSpacing: 1.4),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        game.hint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: game.observe,
                          child: Text(game.inPlanet ? 'Observar' : 'Aterrizar'),
                        ),
                      ),
                      const SizedBox(height: 88),
                    ],
                  ),
                ),
              ),
            ),
            if (line != null)
              Positioned.fill(
                child: GestureDetector(
                  onTap: game.dismissLine,
                  child: ColoredBox(
                    color: const Color(0xCC100E18),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              line!.kicker.toUpperCase(),
                              style: const TextStyle(
                                color: AppTheme.accentGold,
                                letterSpacing: 4,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              line!.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppTheme.textLight,
                                fontSize: 22,
                                height: 1.45,
                                fontWeight: FontWeight.w300,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 28),
                            const Text(
                              'toca para seguir',
                              style: TextStyle(color: Colors.white54, letterSpacing: 2, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
