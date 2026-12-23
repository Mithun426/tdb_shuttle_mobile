import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/cancel_booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_bookings.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_state.dart';

class BookingsBloc extends Bloc<BookingsEvent, BookingsState> {
  BookingsBloc({
    required GetBookings getBookings,
    required CancelBooking cancelBooking,
  })  : _getBookings = getBookings,
        _cancelBooking = cancelBooking,
        super(const BookingsInitial()) {
    on<LoadBookings>(_onLoadBookings);
    on<CancelBookingRequested>(_onCancelBookingRequested);
  }

  final GetBookings _getBookings;
  final CancelBooking _cancelBooking;

  Future<void> _onLoadBookings(
    LoadBookings event,
    Emitter<BookingsState> emit,
  ) async {
    emit(const BookingsLoading());
    final result = await _getBookings();
    result.fold(
      onFailure: (failure) => emit(BookingsError(failure.message)),
      onSuccess: (bookings) => emit(BookingsLoaded(bookings)),
    );
  }

  Future<void> _onCancelBookingRequested(
    CancelBookingRequested event,
    Emitter<BookingsState> emit,
  ) async {
    final result = await _cancelBooking(event.bookingId);
    await result.fold(
      onFailure: (failure) async => emit(BookingsError(failure.message)),
      onSuccess: (_) async {
        final refreshed = await _getBookings();
        refreshed.fold(
          onFailure: (failure) => emit(BookingsError(failure.message)),
          onSuccess: (bookings) => emit(BookingsLoaded(bookings)),
        );
      },
    );
  }
}
