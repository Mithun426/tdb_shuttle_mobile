import 'package:equatable/equatable.dart';

sealed class RoutesEvent extends Equatable {
  const RoutesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadShuttleRoutes extends RoutesEvent {
  const LoadShuttleRoutes();
}
