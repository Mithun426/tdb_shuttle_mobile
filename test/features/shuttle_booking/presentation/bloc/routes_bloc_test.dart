import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdb_shuttle_mobile/core/error/failures.dart';
import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_state.dart';

class MockGetShuttleRoutes extends Mock implements GetShuttleRoutes {}

void main() {
  late MockGetShuttleRoutes mockGetShuttleRoutes;

  final sampleRoutes = [
    ShuttleRoute(
      id: 'route-1',
      busNumber: 'SH-101',
      origin: 'Central Station',
      destination: 'Tech Park',
      departureTime: DateTime(2026, 12, 23, 8, 30),
      arrivalTime: DateTime(2026, 12, 23, 9, 15),
      pricePerSeat: 5.5,
      totalSeats: 20,
      availableSeats: 16,
    ),
  ];

  setUp(() {
    mockGetShuttleRoutes = MockGetShuttleRoutes();
  });

  group('RoutesBloc', () {
    blocTest<RoutesBloc, RoutesState>(
      'emits [RoutesLoading, RoutesLoaded] when LoadShuttleRoutes succeeds',
      build: () {
        when(() => mockGetShuttleRoutes()).thenAnswer(
          (_) async => Success(sampleRoutes),
        );
        return RoutesBloc(getShuttleRoutes: mockGetShuttleRoutes);
      },
      act: (bloc) => bloc.add(const LoadShuttleRoutes()),
      expect: () => [
        const RoutesLoading(),
        RoutesLoaded(sampleRoutes),
      ],
    );

    blocTest<RoutesBloc, RoutesState>(
      'emits [RoutesLoading, RoutesError] when LoadShuttleRoutes fails',
      build: () {
        when(() => mockGetShuttleRoutes()).thenAnswer(
          (_) async => const FailureResult(ServerFailure('Network error')),
        );
        return RoutesBloc(getShuttleRoutes: mockGetShuttleRoutes);
      },
      act: (bloc) => bloc.add(const LoadShuttleRoutes()),
      expect: () => const [
        RoutesLoading(),
        RoutesError('Network error'),
      ],
    );
  });
}
