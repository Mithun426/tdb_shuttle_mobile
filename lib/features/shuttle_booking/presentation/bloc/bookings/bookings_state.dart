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
  const BookingsLoaded(this.bookings);

  final List<Booking> bookings;

  @override
  List<Object?> get props => [bookings];
}

final class BookingsError extends BookingsState {
  const BookingsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
