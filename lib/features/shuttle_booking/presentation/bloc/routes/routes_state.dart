import 'package:equatable/equatable.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';

sealed class RoutesState extends Equatable {
  const RoutesState();

  @override
  List<Object?> get props => [];
}

final class RoutesInitial extends RoutesState {
  const RoutesInitial();
}

final class RoutesLoading extends RoutesState {
  const RoutesLoading();
}

final class RoutesLoaded extends RoutesState {
  const RoutesLoaded(this.routes);

  final List<ShuttleRoute> routes;

  @override
  List<Object?> get props => [routes];
}

final class RoutesError extends RoutesState {
  const RoutesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
