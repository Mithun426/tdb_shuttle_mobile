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

  testWidgets('books seats and updates remaining seats for a selected trip', (
    tester,
  ) async {
    final router = AppRouter.createRouter();
    await tester.pumpWidget(ShuttleBookingApp(router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();

    expect(find.text('10 seats remaining'), findsOneWidget);
    await tester.tap(find.text('10 seats remaining'));
    await tester.pumpAndSettle();

    expect(find.text('Shuttle Seats'), findsNothing);
    expect(find.text('Book Shuttle Seats'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('pilgrim_name_field')),
      'Test Pilgrim',
    );
    await tester.enterText(
      find.byKey(const Key('pilgrim_phone_field')),
      '9876543210',
    );
    await tester.enterText(find.byKey(const Key('seat_count_field')), '11');
    await tester.tap(find.byKey(const Key('confirm_booking_button')));
    await tester.pump();
    expect(find.text('Only 10 seats remaining.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('seat_count_field')), '3');
    await tester.tap(find.byKey(const Key('confirm_booking_button')));
    await tester.tap(find.byKey(const Key('confirm_booking_button')));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);

    await tester.tap(find.text('Back to Trips'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    expect(find.text('7 seats remaining'), findsOneWidget);
  });
}
