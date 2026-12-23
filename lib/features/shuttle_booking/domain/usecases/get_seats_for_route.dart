import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class GetSeatsForRoute {
  const GetSeatsForRoute(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<List<Seat>>> call(String routeId) =>
      _repository.getSeatsForRoute(routeId);
}
