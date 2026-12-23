import 'package:equatable/equatable.dart';

sealed class TripListEvent extends Equatable {
  const TripListEvent();

  @override
  List<Object?> get props => [];
}

final class LoadInitialTrips extends TripListEvent {
  const LoadInitialTrips();
}

final class SelectRoute extends TripListEvent {
  const SelectRoute(this.routeId);

  final String routeId;

  @override
  List<Object?> get props => [routeId];
}

final class SelectDate extends TripListEvent {
  const SelectDate(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class RefreshTrips extends TripListEvent {
  const RefreshTrips();
}

final class RestorePreviousSelection extends TripListEvent {
  const RestorePreviousSelection();
}
