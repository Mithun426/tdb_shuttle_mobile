import 'package:equatable/equatable.dart';

sealed class BookingsEvent extends Equatable {
  const BookingsEvent();

  @override
  List<Object?> get props => [];
}

final class LoadBookings extends BookingsEvent {
  const LoadBookings();
}

final class CancelBookingRequested extends BookingsEvent {
  const CancelBookingRequested(this.bookingId);

  final String bookingId;

  @override
  List<Object?> get props => [bookingId];
}
