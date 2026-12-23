import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_trips.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_state.dart';

class TripListBloc extends Bloc<TripListEvent, TripListState> {
  TripListBloc({
    required GetShuttleRoutes getShuttleRoutes,
    required GetTrips getTrips,
    DateTime? initialDate,
  })  : _getShuttleRoutes = getShuttleRoutes,
        _getTrips = getTrips,
        super(
          TripListState(
            selectedDate: _normalizeDate(initialDate ?? DateTime.now()),
          ),
        ) {
    on<LoadInitialTrips>(_onLoadInitialTrips);
    on<SelectRoute>(_onSelectRoute);
    on<SelectDate>(_onSelectDate);
    on<RefreshTrips>(_onRefreshTrips);
  }

  final GetShuttleRoutes _getShuttleRoutes;
  final GetTrips _getTrips;

  static DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> _onLoadInitialTrips(
    LoadInitialTrips event,
    Emitter<TripListState> emit,
  ) async {
    emit(state.copyWith(status: TripListStatus.loadingRoutes));
    final routesResult = await _getShuttleRoutes();

    await routesResult.fold(
      onFailure: (failure) async => emit(
        state.copyWith(
          status: TripListStatus.routesError,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (routes) async {
        if (routes.isEmpty) {
          emit(
            state.copyWith(
              status: TripListStatus.loaded,
              routes: const [],
              trips: const [],
            ),
          );
          return;
        }

        final routeId = state.selectedRouteId ?? routes.first.id;
        emit(
          state.copyWith(
            status: TripListStatus.loadingTrips,
            routes: routes,
            selectedRouteId: routeId,
          ),
        );
        await _fetchTrips(routeId, state.selectedDate, emit);
      },
    );
  }

  Future<void> _onSelectRoute(
    SelectRoute event,
    Emitter<TripListState> emit,
  ) async {
    if (event.routeId == state.selectedRouteId &&
        state.status == TripListStatus.loaded) {
      return;
    }
    emit(
      state.copyWith(
        status: TripListStatus.loadingTrips,
        selectedRouteId: event.routeId,
      ),
    );
    await _fetchTrips(event.routeId, state.selectedDate, emit);
  }

  Future<void> _onSelectDate(
    SelectDate event,
    Emitter<TripListState> emit,
  ) async {
    final normalized = _normalizeDate(event.date);
    final routeId = state.selectedRouteId;
    if (routeId == null) {
      emit(state.copyWith(selectedDate: normalized));
      return;
    }
    emit(
      state.copyWith(
        status: TripListStatus.loadingTrips,
        selectedDate: normalized,
      ),
    );
    await _fetchTrips(routeId, normalized, emit);
  }

  Future<void> _onRefreshTrips(
    RefreshTrips event,
    Emitter<TripListState> emit,
  ) async {
    final routeId = state.selectedRouteId;
    if (routeId == null) {
      add(const LoadInitialTrips());
      return;
    }
    emit(state.copyWith(status: TripListStatus.loadingTrips));
    await _fetchTrips(routeId, state.selectedDate, emit);
  }

  Future<void> _fetchTrips(
    String routeId,
    DateTime date,
    Emitter<TripListState> emit,
  ) async {
    final result = await _getTrips(
      GetTripsParams(routeId: routeId, date: date),
    );
    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: TripListStatus.tripsError,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (trips) => emit(
        state.copyWith(
          status: TripListStatus.loaded,
          trips: trips,
        ),
      ),
    );
  }
}
