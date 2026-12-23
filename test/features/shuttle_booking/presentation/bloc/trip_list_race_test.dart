import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_trips.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_state.dart';

class MockGetShuttleRoutes extends Mock implements GetShuttleRoutes {}

class MockGetTrips extends Mock implements GetTrips {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      GetTripsParams(routeId: 'route-a', date: DateTime(2026, 12, 27)),
    );
  });

  test('slow earlier response cannot overwrite a newer route', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final routes = MockGetShuttleRoutes();
    final trips = MockGetTrips();
    final slowResponse = Completer<Result<List<Trip>>>();

    when(() => routes()).thenAnswer(
      (_) async => Success([
        const ShuttleRoute(
          id: 'route-a',
          name: 'A',
          origin: 'A',
          destination: 'B',
          pricePerSeat: 60,
          estimatedDurationMinutes: 45,
        ),
        const ShuttleRoute(
          id: 'route-b',
          name: 'B',
          origin: 'B',
          destination: 'C',
          pricePerSeat: 60,
          estimatedDurationMinutes: 45,
        ),
      ]),
    );
    when(() => trips(any())).thenAnswer((invocation) {
      final params = invocation.positionalArguments.first as GetTripsParams;
      if (params.routeId == 'route-a') return slowResponse.future;
      return Future.value(
        Success([
          Trip(
            id: 'trip-b',
            routeId: 'route-b',
            routeName: 'B',
            busNumber: 'BUS-B',
            departureTime: DateTime(2026, 12, 27, 18),
            arrivalTime: DateTime(2026, 12, 27, 19),
            pricePerSeat: 60,
            totalSeats: 20,
            availableSeats: 10,
          ),
        ]),
      );
    });

    final bloc = TripListBloc(
      getShuttleRoutes: routes,
      getTrips: trips,
      preferences: preferences,
      initialRouteId: 'route-a',
      initialDate: DateTime(2026, 12, 27),
    );
    bloc.add(const LoadInitialTrips());
    await bloc.stream.firstWhere(
      (state) => state.status == TripListStatus.loadingTrips,
    );
    bloc.add(const SelectRoute('route-b'));
    await bloc.stream.firstWhere(
      (state) =>
          state.status == TripListStatus.loaded &&
          state.selectedRouteId == 'route-b',
    );

    slowResponse.complete(
      Success([
        Trip(
          id: 'trip-a',
          routeId: 'route-a',
          routeName: 'A',
          busNumber: 'BUS-A',
          departureTime: DateTime(2026, 12, 27, 18),
          arrivalTime: DateTime(2026, 12, 27, 19),
          pricePerSeat: 60,
          totalSeats: 20,
          availableSeats: 10,
        ),
      ]),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.selectedRouteId, 'route-b');
    expect(bloc.state.trips.single.id, 'trip-b');
    await bloc.close();
  });
}
