import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class CreateBookingParams extends Equatable {
  const CreateBookingParams({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.numberOfSeats,
    this.maxAvailableSeats,
    this.idempotencyKey,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int numberOfSeats;
  final int? maxAvailableSeats;
  final String? idempotencyKey;

  @override
  List<Object?> get props => [
        tripId,
        pilgrimName,
        phone,
        numberOfSeats,
        maxAvailableSeats,
        idempotencyKey,
      ];
}

class CreateBooking {
  const CreateBooking(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<Booking>> call(CreateBookingParams params) async {
    final trimmedTripId = params.tripId.trim();
    if (trimmedTripId.isEmpty) {
      return const FailureResult(ValidationFailure('Invalid trip selected.'));
    }

    final trimmedName = params.pilgrimName.trim();
    if (trimmedName.isEmpty) {
      return const FailureResult(
        ValidationFailure('Pilgrim name is required.'),
      );
    }

    final digitsOnly = params.phone.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7) {
      return const FailureResult(
        ValidationFailure('Enter a valid phone number (at least 7 digits).'),
      );
    }

    if (params.numberOfSeats < 1) {
      return const FailureResult(
        ValidationFailure('Select at least 1 seat.'),
      );
    }

    if (params.maxAvailableSeats != null &&
        params.numberOfSeats > params.maxAvailableSeats!) {
      return FailureResult(
        ValidationFailure(
          'Cannot book ${params.numberOfSeats} seats; only ${params.maxAvailableSeats} remaining.',
        ),
      );
    }

    return _repository.createBooking(
      tripId: trimmedTripId,
      pilgrimName: trimmedName,
      phone: params.phone.trim(),
      numberOfSeats: params.numberOfSeats,
      idempotencyKey: params.idempotencyKey,
    );
  }
}
