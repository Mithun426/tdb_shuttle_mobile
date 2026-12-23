import 'package:equatable/equatable.dart';

sealed class SeatSelectionEvent extends Equatable {
  const SeatSelectionEvent();

  @override
  List<Object?> get props => [];
}

final class LoadSeats extends SeatSelectionEvent {
  const LoadSeats(this.routeId);

  final String routeId;

  @override
  List<Object?> get props => [routeId];
}

final class ToggleSeat extends SeatSelectionEvent {
  const ToggleSeat(this.seatNumber);

  final String seatNumber;

  @override
  List<Object?> get props => [seatNumber];
}

final class ConfirmSeatBooking extends SeatSelectionEvent {
  const ConfirmSeatBooking({
    required this.routeId,
    required this.passengerName,
  });

  final String routeId;
  final String passengerName;

  @override
  List<Object?> get props => [routeId, passengerName];
}
