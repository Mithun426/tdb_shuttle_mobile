import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/mock_shuttle_api_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

void main() {
  late MockShuttleApiDataSource dataSource;

  setUp(() {
    dataSource = MockShuttleApiDataSource(
      api: MockShuttleApi(failureRate: 0.0, minDelayMs: 0, maxDelayMs: 0),
    );
  });

  group('MockShuttleApiDataSource', () {
    test('returns seeded shuttle routes including Nilakkal - Pamba', () async {
      final routes = await dataSource.getShuttleRoutes();
      expect(routes, isNotEmpty);
      expect(routes.first.id, 'route-nilakkal-pamba');
    });

    test('books available seats and prevents double booking', () async {
      final initialSeats = await dataSource.getSeatsForRoute(
        'route-nilakkal-pamba',
      );
      final seat3C = initialSeats.firstWhere((s) => s.seatNumber == '3C');
      expect(seat3C.status, SeatStatus.available);

      final booking = await dataSource.bookSeats(
        routeId: 'route-nilakkal-pamba',
        seatNumbers: ['3C', '3D'],
        passengerName: 'Alex Rivera',
      );

      expect(booking.status, BookingStatus.confirmed);
      expect(booking.seatNumbers, ['3C', '3D']);
      expect(booking.totalPrice, 120.0);

      final updatedSeats = await dataSource.getSeatsForRoute(
        'route-nilakkal-pamba',
      );
      expect(
        updatedSeats.firstWhere((s) => s.seatNumber == '3C').status,
        SeatStatus.booked,
      );

      expect(
        () => dataSource.bookSeats(
          routeId: 'route-nilakkal-pamba',
          seatNumbers: ['3C'],
          passengerName: 'Sam Lee',
        ),
        throwsA(isA<SeatUnavailableException>()),
      );
    });

    test(
      'cancelling a booking frees seats and marks booking cancelled',
      () async {
        await dataSource.getSeatsForRoute('route-nilakkal-pamba');
        final booking = await dataSource.bookSeats(
          routeId: 'route-nilakkal-pamba',
          seatNumbers: ['3C'],
          passengerName: 'Alex Rivera',
        );

        final cancelled = await dataSource.cancelBooking(booking.id);
        expect(cancelled.status, BookingStatus.cancelled);

        final seatsAfterCancel = await dataSource.getSeatsForRoute(
          'route-nilakkal-pamba',
        );
        expect(
          seatsAfterCancel.firstWhere((s) => s.seatNumber == '3C').status,
          SeatStatus.available,
        );
      },
    );
  });
}
