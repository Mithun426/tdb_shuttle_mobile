import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/routes/routes_state.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/widgets/route_card.dart';

class RoutesPage extends StatelessWidget {
  const RoutesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RoutesBloc>()..add(const LoadShuttleRoutes()),
      child: const _RoutesView(),
    );
  }
}

class _RoutesView extends StatelessWidget {
  const _RoutesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shuttle Schedules'),
        actions: [
          IconButton(
            tooltip: 'My Bookings',
            icon: const Icon(Icons.confirmation_number_outlined),
            onPressed: () => context.pushNamed(AppRoutes.myBookingsName),
          ),
        ],
      ),
      body: BlocBuilder<RoutesBloc, RoutesState>(
        builder: (context, state) {
          return switch (state) {
            RoutesInitial() || RoutesLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            RoutesError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context
                            .read<RoutesBloc>()
                            .add(const LoadShuttleRoutes()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            RoutesLoaded(:final routes) => RefreshIndicator(
                onRefresh: () async {
                  final bloc = context.read<RoutesBloc>();
                  final next =
                      bloc.stream.firstWhere((s) => s is! RoutesLoading);
                  bloc.add(const LoadShuttleRoutes());
                  await next;
                },
                child: routes.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text('No shuttle routes available.'),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: routes.length,
                        itemBuilder: (context, index) {
                          final route = routes[index];
                          return RouteCard(
                            route: route,
                            onTap: () => context.pushNamed(
                              AppRoutes.seatSelectionName,
                              pathParameters: {'routeId': route.id},
                              extra: route,
                            ),
                          );
                        },
                      ),
              ),
          };
        },
      ),
    );
  }
}
