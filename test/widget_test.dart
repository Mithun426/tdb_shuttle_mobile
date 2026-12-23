import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/core/config/app_config.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
    await initDependencies(
      config: const AppConfig(
        useMockApi: true,
        mockMinDelayMs: 0,
        mockMaxDelayMs: 0,
        mockFailureRate: 0.0,
      ),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('Trip list loads routes and dates', (WidgetTester tester) async {
    final router = AppRouter.createRouter();
    await tester.pumpWidget(ShuttleBookingApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Shuttle Trips'), findsOneWidget);
    expect(find.text('Route'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
  });
}
