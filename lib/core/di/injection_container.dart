import 'package:get_it/get_it.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/core/config/app_config.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/mock_shuttle_api_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/real_shuttle_api_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/repositories/shuttle_booking_repository_impl.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/repositories/shuttle_booking_repository.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/book_seats.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/cancel_booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_bookings.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_seats_for_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies({
  AppConfig config = const AppConfig(),
}) async {
  // Config
  sl.registerLazySingleton<AppConfig>(() => config);

  // Data Sources (Mock vs Real API switch)
  sl.registerLazySingleton<ShuttleRemoteDataSource>(() {
    if (config.useMockApi) {
      return MockShuttleApiDataSource(
        api: MockShuttleApi(
          failureRate: config.mockFailureRate,
          minDelayMs: config.mockMinDelayMs,
          maxDelayMs: config.mockMaxDelayMs,
        ),
      );
    }
    return RealShuttleApiDataSource(baseUrl: config.apiBaseUrl);
  });

  // Repository
  sl.registerLazySingleton<ShuttleBookingRepository>(
    () => ShuttleBookingRepositoryImpl(sl<ShuttleRemoteDataSource>()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetShuttleRoutes(sl()));
  sl.registerLazySingleton(() => GetSeatsForRoute(sl()));
  sl.registerLazySingleton(() => BookSeats(sl()));
  sl.registerLazySingleton(() => GetBookings(sl()));
  sl.registerLazySingleton(() => CancelBooking(sl()));

  // BLoCs (factories so each screen gets a fresh instance)
  sl.registerFactory(() => RoutesBloc(getShuttleRoutes: sl()));
  sl.registerFactory(
    () => SeatSelectionBloc(
      getSeatsForRoute: sl(),
      bookSeats: sl(),
    ),
  );
  sl.registerFactory(
    () => BookingsBloc(
      getBookings: sl(),
      cancelBooking: sl(),
    ),
  );
}
