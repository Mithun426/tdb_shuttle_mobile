import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_shuttle_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/usecases/get_trips.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/trip_list/trip_list_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:tdb_shuttle_mobile/main.dart';

class TripListPage extends StatelessWidget {
  const TripListPage({super.key, this.initialRouteId, this.initialDate});

  final String? initialRouteId;
  final DateTime? initialDate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripListBloc(
        getShuttleRoutes: sl<GetShuttleRoutes>(),
        getTrips: sl<GetTrips>(),
        preferences: sl<SharedPreferences>(),
        initialRouteId: initialRouteId,
        initialDate: initialDate,
      )..add(const LoadInitialTrips()),
      child: const _TripListView(),
    );
  }
}

class _TripListView extends StatelessWidget {
  const _TripListView();

  String _formatDateLabel(
    DateTime date,
    DateTime today,
    AppLocalizations l10n,
  ) {
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final diff = date.difference(normalizedToday).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.tomorrow;
    return DateFormat.MMMEd(l10n.localeName).format(date);
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeScope = LocaleScope.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dates = List.generate(7, (i) => today.add(Duration(days: i)));

    final bloc = context.read<TripListBloc>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (bloc.canRestoreSelection) {
          bloc.add(const RestorePreviousSelection());
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.shuttleTrips),
          actions: [
            Semantics(
              label: l10n.language,
              button: true,
              child: PopupMenuButton<String>(
                tooltip: l10n.language,
                onSelected: (code) => localeScope.setLocale(Locale(code)),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'en', child: Text(l10n.english)),
                  PopupMenuItem(value: 'ml', child: Text(l10n.malayalam)),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.language),
                ),
              ),
            ),
            IconButton(
              tooltip: 'My Bookings',
              icon: const Icon(Icons.confirmation_number_outlined),
              onPressed: () => context.pushNamed(AppRoutes.myBookingsName),
            ),
          ],
        ),
        body: BlocBuilder<TripListBloc, TripListState>(
          builder: (context, state) {
            if (state.status == TripListStatus.initial ||
                state.status == TripListStatus.loadingRoutes) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == TripListStatus.routesError) {
              return _ErrorView(
                message: state.errorMessage ?? 'Failed to load routes.',
                onRetry: () =>
                    context.read<TripListBloc>().add(const LoadInitialTrips()),
              );
            }

            if (state.routes.isEmpty) {
              return const Center(child: Text('No shuttle routes available.'));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Route selector
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: DropdownButtonFormField<String>(
                    initialValue: state.selectedRouteId,
                    decoration: InputDecoration(
                      labelText: l10n.route,
                      prefixIcon: const Icon(Icons.route_outlined),
                    ),
                    items: state.routes
                        .map(
                          (r) => DropdownMenuItem<String>(
                            value: r.id,
                            child: Text(
                              '${r.name} (₹${r.pricePerSeat.toStringAsFixed(0)})',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (routeId) {
                      if (routeId != null) {
                        context.read<TripListBloc>().add(SelectRoute(routeId));
                      }
                    },
                  ),
                ),
                // Date selector
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: dates.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final date = dates[index];
                      final isSelected =
                          state.selectedDate.year == date.year &&
                          state.selectedDate.month == date.month &&
                          state.selectedDate.day == date.day;
                      return Semantics(
                        label: _formatDateLabel(date, today, l10n),
                        button: true,
                        selected: isSelected,
                        child: SizedBox(
                          height: 56,
                          child: ChoiceChip(
                            label: Text(_formatDateLabel(date, today, l10n)),
                            selected: isSelected,
                            onSelected: (_) => context.read<TripListBloc>().add(
                              SelectDate(date),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Trips list
                Expanded(
                  child: switch (state.status) {
                    TripListStatus.loadingTrips => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    TripListStatus.tripsError => _ErrorView(
                      message: state.errorMessage ?? 'Failed to load trips.',
                      onRetry: () => context.read<TripListBloc>().add(
                        const RefreshTrips(),
                      ),
                    ),
                    _ => RefreshIndicator(
                      onRefresh: () async {
                        final bloc = context.read<TripListBloc>();
                        final next = bloc.stream.firstWhere(
                          (s) => s.status != TripListStatus.loadingTrips,
                        );
                        bloc.add(const RefreshTrips());
                        await next;
                      },
                      child: state.trips.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 100),
                                Center(
                                  child: Text(
                                    'No trips available for this date.',
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: state.trips.length,
                              itemBuilder: (context, index) {
                                final trip = state.trips[index];
                                return _TripCard(
                                  trip: trip,
                                  now: now,
                                  timeFormatter: _formatTime,
                                  onTap: () async {
                                    await context.pushNamed(
                                      AppRoutes.bookingFormName,
                                      pathParameters: {'tripId': trip.id},
                                      extra: trip,
                                    );
                                    if (context.mounted) {
                                      context.read<TripListBloc>().add(
                                        const RefreshTrips(),
                                      );
                                    }
                                  },
                                );
                              },
                            ),
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.now,
    required this.timeFormatter,
    required this.onTap,
  });

  final Trip trip;
  final DateTime now;
  final String Function(DateTime) timeFormatter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final departed = trip.hasDeparted(now);
    final full = trip.isFull;
    final bookable = trip.canBook(now);

    final String statusText;
    final Color badgeColor;
    final Color badgeTextColor;

    if (departed) {
      statusText = 'Departed';
      badgeColor = colorScheme.surfaceContainerHighest;
      badgeTextColor = colorScheme.onSurfaceVariant;
    } else if (full) {
      statusText = 'Full';
      badgeColor = colorScheme.errorContainer;
      badgeTextColor = colorScheme.onErrorContainer;
    } else {
      statusText = '${trip.availableSeats} seats remaining';
      badgeColor = colorScheme.primaryContainer;
      badgeTextColor = colorScheme.onPrimaryContainer;
    }

    return Semantics(
      button: bookable,
      enabled: bookable,
      label:
          '${trip.routeName}, ${timeFormatter(trip.departureTime)}, ${departed
              ? 'departed'
              : full
              ? 'full'
              : '${trip.availableSeats} seats remaining'}',
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: bookable ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Opacity(
              opacity: bookable ? 1.0 : 0.6,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${timeFormatter(trip.departureTime)} → ${timeFormatter(trip.arrivalTime)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${trip.busNumber} • ${trip.routeName}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusText,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: badgeTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (bookable)
                      Icon(Icons.chevron_right, color: colorScheme.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
