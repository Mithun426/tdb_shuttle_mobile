import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';

sealed class BookingsState extends Equatable {
  const BookingsState();

  @override
  List<Object?> get props => [];
}

final class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

final class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

final class BookingsLoaded extends BookingsState {
  const BookingsLoaded(
    this.bookings, {
    this.cancellingBookingId,
    this.actionError,
  });

  final List<Booking> bookings;
  final String? cancellingBookingId;
  final String? actionError;

  @override
  List<Object?> get props => [bookings, cancellingBookingId, actionError];
}

final class BookingsError extends BookingsState {
  const BookingsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
