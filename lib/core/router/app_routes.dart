/// Centralized route names and path definitions for [GoRouter].
abstract final class AppRoutes {
  static const String tripListName = 'trip-list';
  static const String tripListPath = '/';

  static const String bookingFormName = 'booking-form';
  static const String bookingFormPath = '/trip/:tripId/book';

  static const String bookingConfirmationName = 'booking-confirmation';
  static const String bookingConfirmationPath = '/booking/confirmation';

  static const String myBookingsName = 'my-bookings';
  static const String myBookingsPath = '/bookings';

  static const String seatSelectionName = 'seat-selection';
  static const String seatSelectionPath = '/routes/:routeId/seats';
}
