/// Centralized route names and path definitions for [GoRouter].
abstract final class AppRoutes {
  static const String routesName = 'routes';
  static const String routesPath = '/';

  static const String seatSelectionName = 'seat-selection';
  static const String seatSelectionPath = '/shuttle/:routeId/seats';

  static const String bookingConfirmationName = 'booking-confirmation';
  static const String bookingConfirmationPath = '/booking/confirmation';

  static const String myBookingsName = 'my-bookings';
  static const String myBookingsPath = '/bookings';
}
