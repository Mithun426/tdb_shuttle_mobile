import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class GetShuttleRoutes {
  const GetShuttleRoutes(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<List<ShuttleRoute>>> call() => _repository.getShuttleRoutes();
}
