import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/mock_shuttle_api_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

void main() {
  late MockShuttleApiDataSource dataSource;

  setUp(() {
    dataSource = MockShuttleApiDataSource(networkDelay: Duration.zero);
  });

  group('MockShuttleApiDataSource', () {
    test('returns seeded shuttle routes', () async {
      final routes = await dataSource.getShuttleRoutes();
      expect(routes, isNotEmpty);
      expect(routes.first.id, 'route-1');
    });

    test('books available seats, updates route availability, and prevents double booking', () async {
      final initialSeats = await dataSource.getSeatsForRoute('route-1');
      final seat2A = initialSeats.firstWhere((s) => s.seatNumber == '2A');
      expect(seat2A.status, SeatStatus.available);

      final booking = await dataSource.bookSeats(
        routeId: 'route-1',
        seatNumbers: ['2A', '2B'],
        passengerName: 'Alex Rivera',
      );

      expect(booking.status, BookingStatus.confirmed);
      expect(booking.seatNumbers, ['2A', '2B']);
      expect(booking.totalPrice, 11.0);

      final updatedSeats = await dataSource.getSeatsForRoute('route-1');
      expect(
        updatedSeats.firstWhere((s) => s.seatNumber == '2A').status,
        SeatStatus.booked,
      );

      expect(
        () => dataSource.bookSeats(
          routeId: 'route-1',
          seatNumbers: ['2A'],
          passengerName: 'Sam Lee',
        ),
        throwsA(isA<SeatUnavailableException>()),
      );
    });

    test('cancelling a booking frees seats and marks booking cancelled', () async {
      final booking = await dataSource.bookSeats(
        routeId: 'route-1',
        seatNumbers: ['2C'],
        passengerName: 'Alex Rivera',
      );

      final cancelled = await dataSource.cancelBooking(booking.id);
      expect(cancelled.status, BookingStatus.cancelled);

      final seatsAfterCancel = await dataSource.getSeatsForRoute('route-1');
      expect(
        seatsAfterCancel.firstWhere((s) => s.seatNumber == '2C').status,
        SeatStatus.available,
      );
    });
  });
}
