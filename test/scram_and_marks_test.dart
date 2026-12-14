import 'package:anxiety_anchor/screens/bridge_screen.dart';
import 'package:anxiety_anchor/screens/scram_drop_screen.dart';
import 'package:anxiety_anchor/widgets/hollow_mark.dart';
import 'package:anxiety_anchor/widgets/hollow_orb.dart';
import 'package:anxiety_anchor/widgets/pendulum_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Scram hold of 1.25s opens a black drop, not Hollow',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpMaterialAppWithL10n(
      tester,
      home: const BridgeScreen(),
      routes: {
        '/wormhole': (_) => const Scaffold(body: Text('WORMHOLE')),
        '/hollow': (_) => const Scaffold(body: Text('HOLLOW')),
      },
    );

    expect(find.text('ETERNAL DANCE'), findsOneWidget);
    expect(find.text('SCRAM · HOLD 1.25s'), findsOneWidget);
    expect(find.byType(PendulumMark), findsOneWidget);
    expect(find.byIcon(Icons.anchor), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PendulumMark)),
    );
    await tester.pump(const Duration(milliseconds: 1240));
    expect(find.byKey(ScramDropScreen.screenKey), findsNothing);
    expect(find.text('HOLLOW'), findsNothing);

    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump();
    expect(find.byKey(ScramDropScreen.screenKey), findsOneWidget);
    expect(find.text('HOLLOW'), findsNothing);
    expect(find.text('WORMHOLE'), findsNothing);
    await gesture.up();

    expect(
      find.text('SIGNAL PURGED. INTEGRITY STABILIZED.'),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 29));
    expect(
      find.text('SIGNAL PURGED. INTEGRITY STABILIZED.'),
      findsNothing,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('SIGNAL PURGED. INTEGRITY STABILIZED.'),
      findsOneWidget,
    );
    await tester.pump(ScramDropScreen.lineDuration);
    await tester.pump();
    expect(find.text('ETERNAL DANCE'), findsOneWidget);
    expect(find.text('HOLLOW'), findsNothing);
  });

  testWidgets('releasing Scram before 1.25s does not open the void',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpMaterialAppWithL10n(
      tester,
      home: const BridgeScreen(),
      routes: {
        '/wormhole': (_) => const Scaffold(body: Text('WORMHOLE')),
      },
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PendulumMark)),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('WORMHOLE'), findsNothing);
    expect(find.text('ETERNAL DANCE'), findsOneWidget);
  });

  testWidgets('Hollow idle mark is a ring, not the Anchor', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: HollowOrb(orbSize: 120, orbGlow: 8),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(HollowMark), findsOneWidget);
    expect(find.byIcon(Icons.anchor), findsNothing);
  });
}
