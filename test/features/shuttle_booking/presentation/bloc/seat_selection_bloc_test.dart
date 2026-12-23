import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/book_seats.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_seats_for_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_state.dart';

class MockGetSeatsForRoute extends Mock implements GetSeatsForRoute {}

class MockBookSeats extends Mock implements BookSeats {}

void main() {
  late MockGetSeatsForRoute mockGetSeatsForRoute;
  late MockBookSeats mockBookSeats;

  const sampleSeats = [
    Seat(
      id: 'route-1-1A',
      seatNumber: '1A',
      row: 1,
      column: 0,
      status: SeatStatus.booked,
      type: SeatType.window,
    ),
    Seat(
      id: 'route-1-2A',
      seatNumber: '2A',
      row: 2,
      column: 0,
      status: SeatStatus.available,
      type: SeatType.window,
    ),
  ];

  final sampleBooking = Booking(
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

  setUpAll(() {
    registerFallbackValue(
      const BookSeatsParams(
        routeId: 'route-1',
        seatNumbers: ['2A'],
        passengerName: 'Alex',
      ),
    );
  });

  setUp(() {
    mockGetSeatsForRoute = MockGetSeatsForRoute();
    mockBookSeats = MockBookSeats();
  });

  group('SeatSelectionBloc', () {
    blocTest<SeatSelectionBloc, SeatSelectionState>(
      'loads seats and toggles only available seats',
      build: () {
        when(() => mockGetSeatsForRoute('route-1')).thenAnswer(
          (_) async => const Success(sampleSeats),
        );
        return SeatSelectionBloc(
          getSeatsForRoute: mockGetSeatsForRoute,
          bookSeats: mockBookSeats,
        );
      },
      act: (bloc) async {
        bloc.add(const LoadSeats('route-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ToggleSeat('1A')); // booked -> ignored
        bloc.add(const ToggleSeat('2A')); // available -> selected
      },
      expect: () => [
        const SeatSelectionState(status: SeatSelectionStatus.loading),
        const SeatSelectionState(
          status: SeatSelectionStatus.loaded,
          seats: sampleSeats,
          selectedSeatNumbers: {},
        ),
        const SeatSelectionState(
          status: SeatSelectionStatus.loaded,
          seats: sampleSeats,
          selectedSeatNumbers: {'2A'},
        ),
      ],
    );

    blocTest<SeatSelectionBloc, SeatSelectionState>(
      'emits booked state when ConfirmSeatBooking succeeds',
      build: () {
        when(() => mockGetSeatsForRoute('route-1')).thenAnswer(
          (_) async => const Success(sampleSeats),
        );
        when(() => mockBookSeats(any())).thenAnswer(
          (_) async => Success(sampleBooking),
        );
        return SeatSelectionBloc(
          getSeatsForRoute: mockGetSeatsForRoute,
          bookSeats: mockBookSeats,
        );
      },
      act: (bloc) async {
        bloc.add(const LoadSeats('route-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ToggleSeat('2A'));
        bloc.add(
          const ConfirmSeatBooking(
            routeId: 'route-1',
            passengerName: 'Alex Rivera',
          ),
        );
      },
      expect: () => [
        const SeatSelectionState(status: SeatSelectionStatus.loading),
        const SeatSelectionState(
          status: SeatSelectionStatus.loaded,
          seats: sampleSeats,
          selectedSeatNumbers: {},
        ),
        const SeatSelectionState(
          status: SeatSelectionStatus.loaded,
          seats: sampleSeats,
          selectedSeatNumbers: {'2A'},
        ),
        const SeatSelectionState(
          status: SeatSelectionStatus.submitting,
          seats: sampleSeats,
          selectedSeatNumbers: {'2A'},
        ),
        SeatSelectionState(
          status: SeatSelectionStatus.booked,
          seats: sampleSeats,
          selectedSeatNumbers: const {'2A'},
          confirmedBooking: sampleBooking,
        ),
      ],
    );

    blocTest<SeatSelectionBloc, SeatSelectionState>(
      'emits error state when ConfirmSeatBooking fails validation',
      build: () {
        when(() => mockBookSeats(any())).thenAnswer(
          (_) async => const FailureResult(
            ValidationFailure('Passenger name cannot be empty.'),
          ),
        );
        return SeatSelectionBloc(
          getSeatsForRoute: mockGetSeatsForRoute,
          bookSeats: mockBookSeats,
        );
      },
      act: (bloc) => bloc.add(
        const ConfirmSeatBooking(
          routeId: 'route-1',
          passengerName: '',
        ),
      ),
      expect: () => const [
        SeatSelectionState(status: SeatSelectionStatus.submitting),
        SeatSelectionState(
          status: SeatSelectionStatus.error,
          errorMessage: 'Passenger name cannot be empty.',
        ),
      ],
    );
  });
}
