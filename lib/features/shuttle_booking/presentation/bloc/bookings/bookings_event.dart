import 'package:equatable/equatable.dart';

sealed class BookingsEvent extends Equatable {
  const BookingsEvent();

  @override
  List<Object?> get props => [];
}

final class LoadBookings extends BookingsEvent {
  const LoadBookings(this.phone);

  final String phone;

  @override
  List<Object?> get props => [phone];
}

final class CancelBookingRequested extends BookingsEvent {
  const CancelBookingRequested({
    required this.bookingId,
    required this.phone,
  });

  final String bookingId;
  final String phone;

  @override
  List<Object?> get props => [bookingId, phone];
}
