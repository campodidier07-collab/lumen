import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lumen/main.dart';
import 'package:lumen/state/journey.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('el menú muestra el viaje', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const LumenApp(),
      ),
    );

    expect(find.text('Echoes'), findsOneWidget);
    expect(find.text('of the Little Prince'), findsOneWidget);
    expect(find.text('Nuevo viaje'), findsOneWidget);
    expect(find.text('Colección'), findsOneWidget);
    expect(find.text('Configuración'), findsOneWidget);
  });
}
