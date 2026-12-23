import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_trips.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_state.dart';

class TripListBloc extends Bloc<TripListEvent, TripListState> {
  TripListBloc({
    required GetShuttleRoutes getShuttleRoutes,
    required GetTrips getTrips,
    required SharedPreferences preferences,
    DateTime? initialDate,
    String? initialRouteId,
  })  : _getShuttleRoutes = getShuttleRoutes,
        _getTrips = getTrips,
        _preferences = preferences,
        super(
          TripListState(
            selectedRouteId:
                initialRouteId ?? preferences.getString(_selectedRouteKey),
            selectedDate: _normalizeDate(
              initialDate ??
                  _parseDate(preferences.getString(_selectedDateKey)) ??
                  DateTime.now(),
            ),
          ),
        ) {
    on<LoadInitialTrips>(_onLoadInitialTrips);
    on<SelectRoute>(_onSelectRoute);
    on<SelectDate>(_onSelectDate);
    on<RefreshTrips>(_onRefreshTrips);
    on<RestorePreviousSelection>(_onRestorePreviousSelection);
  }

  final GetShuttleRoutes _getShuttleRoutes;
  final GetTrips _getTrips;
  final SharedPreferences _preferences;
  int _selectionRequest = 0;
  final List<(String?, DateTime)> _selectionHistory = [];

  bool get canRestoreSelection => _selectionHistory.isNotEmpty;

  static const _selectedRouteKey = 'trip_list_selected_route';
  static const _selectedDateKey = 'trip_list_selected_date';

  static DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime? _parseDate(String? value) {
    if (value == null) return null;
    final parsed = DateTime.tryParse(value);
    return parsed == null ? null : _normalizeDate(parsed);
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<void> _persistSelection(String routeId, DateTime date) async {
    await _preferences.setString(_selectedRouteKey, routeId);
    await _preferences.setString(_selectedDateKey, _dateKey(date));
  }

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

        var routeId = state.selectedRouteId ?? routes.first.id;
        if (!routes.any((route) => route.id == routeId)) {
          routeId = routes.first.id;
        }
        emit(
          state.copyWith(
            status: TripListStatus.loadingTrips,
            routes: routes,
            selectedRouteId: routeId,
          ),
        );
        await _persistSelection(routeId, state.selectedDate);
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
    if (state.selectedRouteId != null) {
      _selectionHistory.add((state.selectedRouteId, state.selectedDate));
    }
    emit(
      state.copyWith(
        status: TripListStatus.loadingTrips,
        selectedRouteId: event.routeId,
      ),
    );
    await _persistSelection(event.routeId, state.selectedDate);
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
    if (state.selectedDate != normalized) {
      _selectionHistory.add((routeId, state.selectedDate));
    }
    emit(
      state.copyWith(
        status: TripListStatus.loadingTrips,
        selectedDate: normalized,
      ),
    );
    await _persistSelection(routeId, normalized);
    await _fetchTrips(routeId, normalized, emit);
  }

  Future<void> _onRestorePreviousSelection(
    RestorePreviousSelection event,
    Emitter<TripListState> emit,
  ) async {
    if (_selectionHistory.isEmpty) return;
    final previous = _selectionHistory.removeLast();
    final routeId = previous.$1;
    final date = _normalizeDate(previous.$2);
    emit(
      state.copyWith(
        status: TripListStatus.loadingTrips,
        selectedRouteId: routeId,
        selectedDate: date,
      ),
    );
    if (routeId != null) {
      await _persistSelection(routeId, date);
      await _fetchTrips(routeId, date, emit);
    }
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
    final requestId = ++_selectionRequest;
    final result = await _getTrips(
      GetTripsParams(routeId: routeId, date: date),
    );
    if (requestId != _selectionRequest ||
        state.selectedRouteId != routeId ||
        _normalizeDate(state.selectedDate) != _normalizeDate(date)) {
      return;
    }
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
