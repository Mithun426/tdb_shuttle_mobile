import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class BookSeatsParams extends Equatable {
  const BookSeatsParams({
    required this.routeId,
    required this.seatNumbers,
    required this.passengerName,
  });

  final String routeId;
  final List<String> seatNumbers;
  final String passengerName;

  @override
  List<Object?> get props => [routeId, seatNumbers, passengerName];
}

class BookSeats {
  const BookSeats(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<Booking>> call(BookSeatsParams params) async {
    final trimmedRouteId = params.routeId.trim();
    if (trimmedRouteId.isEmpty) {
      return const FailureResult(
        ValidationFailure('Invalid shuttle route.'),
      );
    }

    final trimmedName = params.passengerName.trim();
    if (trimmedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('Passenger name cannot be empty.'),
      );
    }

    final normalizedSeats =
        params.seatNumbers.map((s) => s.trim().toUpperCase()).toList();
    if (normalizedSeats.isEmpty) {
      return const FailureResult(
        ValidationFailure('Please select at least one seat.'),
      );
    }
    if (normalizedSeats.toSet().length != normalizedSeats.length) {
      return const FailureResult(
        ValidationFailure('Duplicate seat numbers are not allowed.'),
      );
    }

    return _repository.bookSeats(
      routeId: trimmedRouteId,
      seatNumbers: normalizedSeats,
      passengerName: trimmedName,
    );
  }
}
