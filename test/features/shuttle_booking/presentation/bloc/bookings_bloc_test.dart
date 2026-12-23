import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/cancel_booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_bookings.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_state.dart';

class MockGetBookings extends Mock implements GetBookings {}

class MockCancelBooking extends Mock implements CancelBooking {}

void main() {
  late MockGetBookings mockGetBookings;
  late MockCancelBooking mockCancelBooking;

  final confirmedBooking = Booking(
    id: 'BK-1001',
    routeId: 'route-1',
    busNumber: 'SH-101',
    origin: 'Central Station',
    destination: 'Tech Park',
    departureTime: DateTime(2026, 12, 23, 8, 30),
    seatNumbers: const ['2A'],
    passengerName: 'Alex Rivera',
    totalPrice: 5.5,
    status: BookingStatus.confirmed,
    createdAt: DateTime(2026, 12, 23, 8, 0),
  );

  final cancelledBooking = Booking(
    id: 'BK-1001',
    routeId: 'route-1',
    busNumber: 'SH-101',
    origin: 'Central Station',
    destination: 'Tech Park',
    departureTime: DateTime(2026, 12, 23, 8, 30),
    seatNumbers: const ['2A'],
    passengerName: 'Alex Rivera',
    totalPrice: 5.5,
    status: BookingStatus.cancelled,
    createdAt: DateTime(2026, 12, 23, 8, 0),
  );

  setUp(() {
    mockGetBookings = MockGetBookings();
    mockCancelBooking = MockCancelBooking();
  });

  group('BookingsBloc', () {
    blocTest<BookingsBloc, BookingsState>(
      'emits [BookingsLoading, BookingsLoaded] on LoadBookings',
      build: () {
        when(() => mockGetBookings('9876543210')).thenAnswer(
          (_) async => Success([confirmedBooking]),
        );
        return BookingsBloc(
          getBookings: mockGetBookings,
          cancelBooking: mockCancelBooking,
        );
      },
      act: (bloc) => bloc.add(const LoadBookings('9876543210')),
      expect: () => [
        const BookingsLoading(),
        BookingsLoaded([confirmedBooking]),
      ],
    );

    blocTest<BookingsBloc, BookingsState>(
      'refreshes bookings after CancelBookingRequested succeeds',
      seed: () => BookingsLoaded([confirmedBooking]),
      build: () {
        when(() => mockCancelBooking('BK-1001')).thenAnswer(
          (_) async => Success(cancelledBooking),
        );
        when(() => mockGetBookings('9876543210')).thenAnswer(
          (_) async => Success([cancelledBooking]),
        );
        return BookingsBloc(
          getBookings: mockGetBookings,
          cancelBooking: mockCancelBooking,
        );
      },
      act: (bloc) => bloc.add(
        const CancelBookingRequested(
          bookingId: 'BK-1001',
          phone: '9876543210',
        ),
      ),
      expect: () => [
        BookingsLoaded(
          [confirmedBooking],
          cancellingBookingId: 'BK-1001',
        ),
        BookingsLoaded([cancelledBooking]),
      ],
    );

    blocTest<BookingsBloc, BookingsState>(
      'preserves bookings list and sets actionError when cancel fails',
      seed: () => BookingsLoaded([confirmedBooking]),
      build: () {
        when(() => mockCancelBooking('BK-1001')).thenAnswer(
          (_) async => const FailureResult(ServerFailure('Network error')),
        );
        return BookingsBloc(
          getBookings: mockGetBookings,
          cancelBooking: mockCancelBooking,
        );
      },
      act: (bloc) => bloc.add(
        const CancelBookingRequested(
          bookingId: 'BK-1001',
          phone: '9876543210',
        ),
      ),
      expect: () => [
        BookingsLoaded(
          [confirmedBooking],
          cancellingBookingId: 'BK-1001',
        ),
        BookingsLoaded(
          [confirmedBooking],
          actionError: 'Network error',
        ),
      ],
    );
  });
}
