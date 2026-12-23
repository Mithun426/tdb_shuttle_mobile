import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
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
  }) =>
      _guard(
        () => _remoteDataSource.createBooking(
          tripId: tripId,
          pilgrimName: pilgrimName,
          phone: phone,
          numberOfSeats: numberOfSeats,
        ),
      );

  @override
  Future<Result<List<Booking>>> getBookings(String phone) =>
      _guard(() => _remoteDataSource.getBookings(phone));

  @override
  Future<Result<Booking>> cancelBooking(String bookingId) =>
      _guard(() => _remoteDataSource.cancelBooking(bookingId));
}
