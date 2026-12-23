import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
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
  Future<Result<List<Seat>>> getSeatsForRoute(String routeId) =>
      _guard(() => _remoteDataSource.getSeatsForRoute(routeId));

  @override
  Future<Result<Booking>> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) =>
      _guard(
        () => _remoteDataSource.bookSeats(
          routeId: routeId,
          seatNumbers: seatNumbers,
          passengerName: passengerName,
        ),
      );

  @override
  Future<Result<List<Booking>>> getBookings() =>
      _guard(_remoteDataSource.getBookings);

  @override
  Future<Result<Booking>> cancelBooking(String bookingId) =>
      _guard(() => _remoteDataSource.cancelBooking(bookingId));
}
