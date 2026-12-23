import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/booking_confirmation_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/booking_form_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/my_bookings_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/seat_selection_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/pages/trip_list_page.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({
    String initialLocation = AppRoutes.tripListPath,
    GlobalKey<NavigatorState>? navigatorKey,
  }) {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: initialLocation,
      redirect: (context, state) {
        if (state.uri.scheme == 'tdbshuttle' && state.uri.host == 'trips') {
          final route = state.uri.queryParameters['route'];
          final date = state.uri.queryParameters['date'];
          final query = <String>[
            if (route != null) 'route=$route',
            if (date != null) 'date=$date',
          ].join('&');
          return query.isEmpty ? '/' : '/?$query';
        }
        return null;
      },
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
                  onPressed: () => context.goNamed(AppRoutes.tripListName),
                  child: const Text('Back to Trips'),
                ),
              ],
            ),
          ),
        ),
      ),
      routes: [
        GoRoute(
          name: AppRoutes.tripListName,
          path: AppRoutes.tripListPath,
          builder: (context, state) {
            final routeCode = state.uri.queryParameters['route'];
            final dateText = state.uri.queryParameters['date'];
            final routeIds = {
              'NLK-PMB': 'route-nilakkal-pamba',
              'PMB-NLK': 'route-pamba-nilakkal',
              'ERU-PMB': 'route-erumeli-pamba',
            };
            return TripListPage(
              initialRouteId: routeIds[routeCode],
              initialDate: dateText == null
                  ? null
                  : DateTime.tryParse(dateText),
            );
          },
        ),
        GoRoute(
          name: AppRoutes.bookingFormName,
          path: AppRoutes.bookingFormPath,
          builder: (context, state) {
            final tripId = state.pathParameters['tripId'] ?? '';
            final trip = state.extra is Trip ? state.extra! as Trip : null;
            return BookingFormPage(tripId: tripId, trip: trip);
          },
        ),
        GoRoute(
          name: AppRoutes.bookingConfirmationName,
          path: AppRoutes.bookingConfirmationPath,
          builder: (context, state) {
            final booking = state.extra is Booking
                ? state.extra! as Booking
                : null;
            return BookingConfirmationPage(booking: booking);
          },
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
          name: AppRoutes.myBookingsName,
          path: AppRoutes.myBookingsPath,
          builder: (context, state) {
            final initialPhone = state.extra is String
                ? state.extra! as String
                : state.uri.queryParameters['phone'];
            return MyBookingsPage(initialPhone: initialPhone);
          },
        ),
      ],
    );
  }
}
