import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';

class GetTripsParams extends Equatable {
  const GetTripsParams({
    required this.routeId,
    required this.date,
  });

  final String routeId;
  final DateTime date;

  @override
  List<Object?> get props => [routeId, date];
}

class GetTrips {
  const GetTrips(this._repository);

  final ShuttleBookingRepository _repository;

  Future<Result<List<Trip>>> call(GetTripsParams params) =>
      _repository.getTrips(routeId: params.routeId, date: params.date);
}
