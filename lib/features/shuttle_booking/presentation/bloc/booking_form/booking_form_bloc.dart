// ignore_for_file: prefer_initializing_formals

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/create_booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/booking_form/booking_form_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/booking_form/booking_form_state.dart';

class BookingFormBloc extends Bloc<BookingFormEvent, BookingFormState> {
  BookingFormBloc({required CreateBooking createBooking})
    : _createBooking = createBooking,
      super(const BookingFormState()) {
    on<SubmitBooking>(_onSubmitBooking);
  }

  final CreateBooking _createBooking;

  Future<void> _onSubmitBooking(
    SubmitBooking event,
    Emitter<BookingFormState> emit,
  ) async {
    if (state.status == BookingFormStatus.submitting ||
        state.status == BookingFormStatus.success) {
      return;
    }

    emit(state.copyWith(status: BookingFormStatus.submitting));

    final result = await _createBooking(
      CreateBookingParams(
        tripId: event.tripId,
        pilgrimName: event.pilgrimName,
        phone: event.phone,
        numberOfSeats: event.numberOfSeats,
        maxAvailableSeats: event.maxAvailableSeats,
        idempotencyKey: event.idempotencyKey,
      ),
    );

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: BookingFormStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (booking) => emit(
        state.copyWith(
          status: BookingFormStatus.success,
          confirmedBooking: booking,
        ),
      ),
    );
  }
}
