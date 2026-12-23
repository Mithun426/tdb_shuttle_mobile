// ignore_for_file: prefer_initializing_formals

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/book_seats.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_seats_for_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_state.dart';

class SeatSelectionBloc extends Bloc<SeatSelectionEvent, SeatSelectionState> {
  SeatSelectionBloc({
    required GetSeatsForRoute getSeatsForRoute,
    required BookSeats bookSeats,
  }) : _getSeatsForRoute = getSeatsForRoute,
       _bookSeats = bookSeats,
       super(const SeatSelectionState()) {
    on<LoadSeats>(_onLoadSeats);
    on<ToggleSeat>(_onToggleSeat);
    on<ConfirmSeatBooking>(_onConfirmSeatBooking);
  }

  final GetSeatsForRoute _getSeatsForRoute;
  final BookSeats _bookSeats;

  Future<void> _onLoadSeats(
    LoadSeats event,
    Emitter<SeatSelectionState> emit,
  ) async {
    emit(state.copyWith(status: SeatSelectionStatus.loading));
    final result = await _getSeatsForRoute(event.routeId);
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: SeatSelectionStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (seats) => emit(
        state.copyWith(
          status: SeatSelectionStatus.loaded,
          seats: seats,
          selectedSeatNumbers: const {},
        ),
      ),
    );
  }

  void _onToggleSeat(ToggleSeat event, Emitter<SeatSelectionState> emit) {
    // Prevent changing selection while submitting or after booking succeeded.
    if (state.status == SeatSelectionStatus.submitting ||
        state.status == SeatSelectionStatus.booked) {
      return;
    }

    final seat = state.seats
        .where((s) => s.seatNumber == event.seatNumber)
        .firstOrNull;
    if (seat == null || !seat.isAvailable) {
      return;
    }

    final updated = Set<String>.from(state.selectedSeatNumbers);
    if (updated.contains(event.seatNumber)) {
      updated.remove(event.seatNumber);
    } else {
      updated.add(event.seatNumber);
    }

    emit(
      state.copyWith(
        status: SeatSelectionStatus.loaded,
        selectedSeatNumbers: updated,
      ),
    );
  }

  Future<void> _onConfirmSeatBooking(
    ConfirmSeatBooking event,
    Emitter<SeatSelectionState> emit,
  ) async {
    // Guard against duplicate submissions.
    if (state.status == SeatSelectionStatus.submitting ||
        state.status == SeatSelectionStatus.booked) {
      return;
    }

    emit(state.copyWith(status: SeatSelectionStatus.submitting));

    final sortedSeats = state.selectedSeatNumbers.toList()..sort();
    final result = await _bookSeats(
      BookSeatsParams(
        routeId: event.routeId,
        seatNumbers: sortedSeats,
        passengerName: event.passengerName,
      ),
    );

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: SeatSelectionStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (booking) => emit(
        state.copyWith(
          status: SeatSelectionStatus.booked,
          confirmedBooking: booking,
        ),
      ),
    );
  }
}
