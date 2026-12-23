import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';

enum TripListStatus {
  initial,
  loadingRoutes,
  routesError,
  loadingTrips,
  loaded,
  tripsError,
}

class TripListState extends Equatable {
  const TripListState({
    this.status = TripListStatus.initial,
    this.routes = const [],
    this.selectedRouteId,
    required this.selectedDate,
    this.trips = const [],
    this.errorMessage,
  });

  final TripListStatus status;
  final List<ShuttleRoute> routes;
  final String? selectedRouteId;
  final DateTime selectedDate;
  final List<Trip> trips;
  final String? errorMessage;

  ShuttleRoute? get selectedRoute =>
      routes.where((r) => r.id == selectedRouteId).firstOrNull;

  TripListState copyWith({
    TripListStatus? status,
    List<ShuttleRoute>? routes,
    String? selectedRouteId,
    DateTime? selectedDate,
    List<Trip>? trips,
    String? errorMessage,
  }) {
    return TripListState(
      status: status ?? this.status,
      routes: routes ?? this.routes,
      selectedRouteId: selectedRouteId ?? this.selectedRouteId,
      selectedDate: selectedDate ?? this.selectedDate,
      trips: trips ?? this.trips,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        routes,
        selectedRouteId,
        selectedDate,
        trips,
        errorMessage,
      ];
}
