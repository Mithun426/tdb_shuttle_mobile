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

  testWidgets('Malayalam switch changes interface and date labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShuttleBookingApp(router: AppRouter.createRouter()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shuttle Trips'), findsOneWidget);
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Malayalam'));
    await tester.pumpAndSettle();

    expect(find.text('ഷട്ടിൽ യാത്രകൾ'), findsOneWidget);
    expect(find.text('ഇന്ന്'), findsOneWidget);
  });

  testWidgets('booking form fields expose semantic labels', (tester) async {
    await tester.pumpWidget(
      ShuttleBookingApp(router: AppRouter.createRouter()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('10 seats remaining').first);
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('pilgrim_name_field')),
        matching: find.byType(TextField),
      ),
    );
    expect(nameField.decoration?.labelText, 'Pilgrim Name');

    final phoneField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('pilgrim_phone_field')),
        matching: find.byType(TextField),
      ),
    );
    expect(phoneField.decoration?.labelText, 'Phone Number');

    final seatsField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('seat_count_field')),
        matching: find.byType(TextField),
      ),
    );
    expect(seatsField.decoration?.labelText, 'Number of Seats');
  });
}
