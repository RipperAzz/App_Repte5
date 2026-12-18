import 'package:eureca_proto1/app.dart';
import 'package:eureca_proto1/core/storage/local_cache.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Full app smoke test across Home, Trends, Alerts, and Profile', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const HealthMonitorApp(),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> scrollHomeTo(Finder finder, {double delta = 200}) async {
      await tester.scrollUntilVisible(
        finder,
        delta,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }

    // 1. Home screen starts in Green normal state with 5 parameters.
    expect(find.text('Todo en tus valores habituales'), findsOneWidget);
    expect(find.text('Temperatura corporal'), findsOneWidget);
    expect(find.text('Ritmo cardíaco'), findsOneWidget);
    await scrollHomeTo(find.text('Frecuencia respiratoria'));
    expect(find.text('Frecuencia respiratoria'), findsOneWidget);
    await scrollHomeTo(find.text('Actividad física'));
    expect(find.text('Actividad física'), findsOneWidget);
    await scrollHomeTo(find.text('Nivel de hidratación'));
    expect(find.text('Nivel de hidratación'), findsOneWidget);

    // 2. Switch demo scenario to Amber and Red via DemoScenarioBar.
    await scrollHomeTo(find.text('Deshidratación (Ámbar)'));
    await tester.tap(find.text('Deshidratación (Ámbar)'));
    await tester.pumpAndSettle();
    await scrollHomeTo(find.text('Posible deshidratación leve'), delta: -200);
    expect(find.text('Posible deshidratación leve'), findsWidgets);

    await scrollHomeTo(find.text('Alerta crítica (Rojo)'));
    await tester.tap(find.text('Alerta crítica (Rojo)'));
    await tester.pumpAndSettle();
    await scrollHomeTo(find.text('Atención urgente recomendada'), delta: -200);
    expect(find.text('Atención urgente recomendada'), findsOneWidget);

    // 3. Navigate to Trends (/trends).
    await tester.tap(find.text('Evolución'));
    await tester.pumpAndSettle();
    expect(find.text('24 horas'), findsOneWidget);
    expect(find.text('7 días'), findsOneWidget);
    expect(find.text('30 días'), findsOneWidget);

    // 4. Navigate to Alerts (/alerts) and acknowledge an alert.
    await tester.tap(find.text('Avisos'));
    await tester.pumpAndSettle();
    expect(find.text('Entendido'), findsOneWidget);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(find.text('Entendido'), findsNothing);
    expect(find.text('Confirmado'), findsWidgets);

    // 5. Navigate to Profile (/profile) and verify profile selector & sharing toggle.
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Persona mayor'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Compartir avisos con cuidadores'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Compartir avisos con cuidadores'), findsOneWidget);
    expect(find.byType(Switch), findsWidgets);
  });
}
