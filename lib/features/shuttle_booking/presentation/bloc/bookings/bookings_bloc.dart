import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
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
    final result = await _getBookings(event.phone);
    result.fold(
      onFailure: (failure) => emit(BookingsError(failure.message)),
      onSuccess: (bookings) => emit(BookingsLoaded(bookings)),
    );
  }

  Future<void> _onCancelBookingRequested(
    CancelBookingRequested event,
    Emitter<BookingsState> emit,
  ) async {
    final current = state;
    if (current is BookingsLoaded && current.cancellingBookingId != null) {
      return;
    }

    if (current is BookingsLoaded) {
      final optimisticBookings = current.bookings.map((booking) {
        if (booking.id != event.bookingId) return booking;
        return Booking(
          id: booking.id,
          routeId: booking.routeId,
          busNumber: booking.busNumber,
          origin: booking.origin,
          destination: booking.destination,
          departureTime: booking.departureTime,
          seatNumbers: booking.seatNumbers,
          passengerName: booking.passengerName,
          totalPrice: booking.totalPrice,
          status: BookingStatus.cancelled,
          createdAt: booking.createdAt,
        );
      }).toList();
      emit(
        BookingsLoaded(
          optimisticBookings,
          cancellingBookingId: event.bookingId,
        ),
      );
    }

    final result = await _cancelBooking(event.bookingId);
    await result.fold(
      onFailure: (failure) async {
        if (current is BookingsLoaded) {
          emit(
            BookingsLoaded(
              current.bookings,
              actionError: failure.message,
            ),
          );
        } else {
          emit(BookingsError(failure.message));
        }
      },
      onSuccess: (_) async {
        final refreshed = await _getBookings(event.phone);
        refreshed.fold(
          onFailure: (failure) {
            if (current is BookingsLoaded) {
              emit(
                BookingsLoaded(
                  current.bookings,
                  actionError: failure.message,
                ),
              );
            } else {
              emit(BookingsError(failure.message));
            }
          },
          onSuccess: (bookings) => emit(BookingsLoaded(bookings)),
        );
      },
    );
  }
}
