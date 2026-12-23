import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class CancelBooking {
  const CancelBooking(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<Booking>> call(String bookingId) =>
      _repository.cancelBooking(bookingId);
}
