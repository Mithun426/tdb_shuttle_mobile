import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

enum SeatSelectionStatus {
  initial,
  loading,
  loaded,
  submitting,
  booked,
  error,
}

class SeatSelectionState extends Equatable {
  const SeatSelectionState({
    this.status = SeatSelectionStatus.initial,
    this.seats = const [],
    this.selectedSeatNumbers = const {},
    this.confirmedBooking,
    this.errorMessage,
  });

  final SeatSelectionStatus status;
  final List<Seat> seats;
  final Set<String> selectedSeatNumbers;
  final Booking? confirmedBooking;
  final String? errorMessage;

  SeatSelectionState copyWith({
    SeatSelectionStatus? status,
    List<Seat>? seats,
    Set<String>? selectedSeatNumbers,
    Booking? confirmedBooking,
    String? errorMessage,
  }) {
    return SeatSelectionState(
      status: status ?? this.status,
      seats: seats ?? this.seats,
      selectedSeatNumbers: selectedSeatNumbers ?? this.selectedSeatNumbers,
      confirmedBooking: confirmedBooking ?? this.confirmedBooking,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        seats,
        selectedSeatNumbers,
        confirmedBooking,
        errorMessage,
      ];
}
