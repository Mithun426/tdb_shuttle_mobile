import 'package:equatable/equatable.dart';

sealed class BookingFormEvent extends Equatable {
  const BookingFormEvent();

  @override
  List<Object?> get props => [];
}

final class SubmitBooking extends BookingFormEvent {
  const SubmitBooking({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.numberOfSeats,
    required this.maxAvailableSeats,
    this.idempotencyKey,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int numberOfSeats;
  final int maxAvailableSeats;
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
