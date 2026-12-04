import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lumen/data/world.dart';
import 'package:lumen/state/journey.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la luz abre los planetas en orden y el recuerdo no se cobra dos veces', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final journey = container.read(journeyProvider.notifier);
    final fresh = container.read(journeyProvider);

    expect(fresh.canEnter(PlanetId.roses), isTrue);
    expect(fresh.canEnter(PlanetId.fox), isFalse);

    expect(journey.collectStar('roses-0'), isTrue);
    expect(journey.collectStar('roses-0'), isFalse);
    expect(journey.collectStar('roses-1'), isTrue);
    expect(container.read(journeyProvider).light, 2);
    expect(container.read(journeyProvider).canEnter(PlanetId.fox), isFalse);

    expect(journey.remember(PlanetId.roses), isTrue);
    expect(journey.remember(PlanetId.roses), isFalse);
    final after = container.read(journeyProvider);
    expect(after.light, 4);
    expect(after.canEnter(PlanetId.fox), isTrue);
    expect(after.canEnter(PlanetId.time), isFalse);
    expect(after.owns('bufanda'), isTrue);
    expect(after.owns('rosa'), isFalse);

    await pumpEventQueue();
    final saved = JourneyData.load(prefs);
    expect(saved.light, 4);
    expect(saved.remembers(PlanetId.roses), isTrue);
  });
}
