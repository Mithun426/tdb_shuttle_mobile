import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/booking_confirmation_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/my_bookings_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/routes_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/seat_selection_page.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({
    String initialLocation = AppRoutes.routesPath,
    GlobalKey<NavigatorState>? navigatorKey,
  }) {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: initialLocation,
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Route "${state.uri}" was not found.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.goNamed(AppRoutes.routesName),
                  child: const Text('Back to Schedules'),
                ),
              ],
            ),
          ),
        ),
      ),
      routes: [
        GoRoute(
          name: AppRoutes.routesName,
          path: AppRoutes.routesPath,
          builder: (context, state) => const RoutesPage(),
        ),
        GoRoute(
          name: AppRoutes.seatSelectionName,
          path: AppRoutes.seatSelectionPath,
          builder: (context, state) {
            final routeId = state.pathParameters['routeId'] ?? '';
            final route = state.extra is ShuttleRoute
                ? state.extra! as ShuttleRoute
                : null;
            return SeatSelectionPage(routeId: routeId, route: route);
          },
        ),
        GoRoute(
          name: AppRoutes.bookingConfirmationName,
          path: AppRoutes.bookingConfirmationPath,
          builder: (context, state) {
            final booking =
                state.extra is Booking ? state.extra! as Booking : null;
            return BookingConfirmationPage(booking: booking);
          },
        ),
        GoRoute(
          name: AppRoutes.myBookingsName,
          path: AppRoutes.myBookingsPath,
          builder: (context, state) => const MyBookingsPage(),
        ),
      ],
    );
  }
}
