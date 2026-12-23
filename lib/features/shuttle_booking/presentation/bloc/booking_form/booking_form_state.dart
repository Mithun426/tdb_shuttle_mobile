import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';

enum BookingFormStatus {
  initial,
  submitting,
  success,
  failure,
}

class BookingFormState extends Equatable {
  const BookingFormState({
    this.status = BookingFormStatus.initial,
    this.confirmedBooking,
    this.errorMessage,
  });

  final BookingFormStatus status;
  final Booking? confirmedBooking;
  final String? errorMessage;

  BookingFormState copyWith({
    BookingFormStatus? status,
    Booking? confirmedBooking,
    String? errorMessage,
  }) {
    return BookingFormState(
      status: status ?? this.status,
      confirmedBooking: confirmedBooking ?? this.confirmedBooking,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, confirmedBooking, errorMessage];
}
