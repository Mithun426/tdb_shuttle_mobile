import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/config/app_config.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_router.dart';
import 'package:tdb_shuttle_mobile/main.dart';

void main() {
  setUp(() async {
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

  testWidgets(
    'Navigates through shuttle schedules, seat selection, confirmation, and my bookings',
    (WidgetTester tester) async {
      final router = AppRouter.createRouter();
      await tester.pumpWidget(ShuttleBookingApp(router: router));
      await tester.pumpAndSettle();

      // 1. RoutesPage displays seeded mock schedules
      expect(find.text('Shuttle Schedules'), findsOneWidget);
      expect(find.text('Nilakkal'), findsWidgets);

      // 2. Tap first route card to navigate via GoRouter to SeatSelectionPage
      await tester.tap(find.text('KSRTC-103'));
      await tester.pumpAndSettle();

      expect(find.text('Driver'), findsOneWidget);
      expect(find.text('2A'), findsOneWidget);

      // 3. Select seat 2A, enter passenger name, and confirm booking
      await tester.tap(find.text('2A'));
      await tester.pump();
      expect(find.text('Seats: 2A'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Jordan Taylor');
      await tester.tap(find.text('Confirm Booking'));
      await tester.pumpAndSettle();

      // 4. Navigated to BookingConfirmationPage
      expect(find.text('Booking Confirmed'), findsOneWidget);
      expect(find.text('Seat(s) Reserved!'), findsOneWidget);
      expect(find.text('Jordan Taylor'), findsOneWidget);

      // 5. Navigate to MyBookingsPage and cancel the booking
      await tester.tap(find.text('View My Bookings'));
      await tester.pumpAndSettle();

      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('Cancel Booking'), findsOneWidget);

      await tester.tap(find.text('Cancel Booking'));
      await tester.pumpAndSettle();

      expect(find.text('CANCELLED'), findsOneWidget);
    },
  );
}
