import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class ShuttleBookingRepositoryImpl implements ShuttleBookingRepository {
  const ShuttleBookingRepositoryImpl(this._remoteDataSource);

  final ShuttleRemoteDataSource _remoteDataSource;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Success(result);
    } on NotFoundException catch (e) {
      return FailureResult(NotFoundFailure(e.message));
    } on SeatUnavailableException catch (e) {
      return FailureResult(SeatUnavailableFailure(e.message));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<ShuttleRoute>>> getShuttleRoutes() =>
      _guard(_remoteDataSource.getShuttleRoutes);

  @override
  Future<Result<List<Trip>>> getTrips({
    required String routeId,
    required DateTime date,
  }) =>
      _guard(() => _remoteDataSource.getTrips(routeId: routeId, date: date));

  @override
  Future<Result<Booking>> createBooking({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int numberOfSeats,
    String? idempotencyKey,
  }) =>
      _guard(
        () => _remoteDataSource.createBooking(
          tripId: tripId,
          pilgrimName: pilgrimName,
          phone: phone,
          numberOfSeats: numberOfSeats,
          idempotencyKey: idempotencyKey,
        ),
      );

  @override
  Future<Result<List<Booking>>> getBookings(String phone) =>
      _guard(() => _remoteDataSource.getBookings(phone));

  @override
  Future<Result<Booking>> cancelBooking(String bookingId) =>
      _guard(() => _remoteDataSource.cancelBooking(bookingId));

  @override
  Future<Result<List<Seat>>> getSeatsForRoute(String routeId) => _guard(
        () async {
          final now = DateTime.now();
          final trips = await _remoteDataSource.getTrips(
            routeId: routeId,
            date: DateTime(now.year, now.month, now.day),
          );
          final trip = trips
              .where((candidate) => candidate.canBook(now))
              .fold<Trip?>(
                null,
                (selected, candidate) =>
                    selected ?? (candidate.availableSeats > 0 ? candidate : null),
              );
          if (trip == null) {
            throw const NotFoundException(
              'No bookable trip found for this route.',
            );
          }

          const columns = ['A', 'B', 'C', 'D'];
          final seats = <Seat>[];
          for (var row = 1; row <= 5; row++) {
            for (var column = 0; column < columns.length; column++) {
              final index = ((row - 1) * columns.length) + column;
              final number = '$row${columns[column]}';
              seats.add(
                Seat(
                  id: '${trip.id}-$number',
                  seatNumber: number,
                  row: row,
                  column: column,
                  status: index < trip.availableSeats
                      ? SeatStatus.available
                      : SeatStatus.booked,
                  type: column == 0 || column == 3
                      ? SeatType.window
                      : SeatType.aisle,
                ),
              );
            }
          }
          return seats;
        },
      );

  @override
  Future<Result<Booking>> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) =>
      _guard(
        () async {
          final now = DateTime.now();
          final trips = await _remoteDataSource.getTrips(
            routeId: routeId,
            date: DateTime(now.year, now.month, now.day),
          );
          final trip = trips
              .where((candidate) =>
                  candidate.canBook(now) &&
                  candidate.availableSeats >= seatNumbers.length)
              .fold<Trip?>(
                null,
                (selected, candidate) => selected ?? candidate,
              );
          if (trip == null) {
            throw const NotFoundException(
              'No suitable bookable trip found for this route.',
            );
          }

          // The legacy seat-selection API predates phone capture.
          return _remoteDataSource.createBooking(
            tripId: trip.id,
            pilgrimName: passengerName,
            phone: '0000000',
            numberOfSeats: seatNumbers.length,
          );
        },
      );
}
