// ignore_for_file: prefer_initializing_formals

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_state.dart';

class RoutesBloc extends Bloc<RoutesEvent, RoutesState> {
  RoutesBloc({required GetShuttleRoutes getShuttleRoutes})
    : _getShuttleRoutes = getShuttleRoutes,
      super(const RoutesInitial()) {
    on<LoadShuttleRoutes>(_onLoadShuttleRoutes);
  }

  final GetShuttleRoutes _getShuttleRoutes;

  Future<void> _onLoadShuttleRoutes(
    LoadShuttleRoutes event,
    Emitter<RoutesState> emit,
  ) async {
    emit(const RoutesLoading());
    final result = await _getShuttleRoutes();
    result.fold(
      onFailure: (failure) => emit(RoutesError(failure.message)),
      onSuccess: (routes) => emit(RoutesLoaded(routes)),
    );
  }
}
