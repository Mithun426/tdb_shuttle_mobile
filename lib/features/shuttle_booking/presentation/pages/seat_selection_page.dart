import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/seat_selection/seat_selection_state.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/widgets/seat_grid_widget.dart';

class SeatSelectionPage extends StatelessWidget {
  const SeatSelectionPage({
    super.key,
    required this.routeId,
    this.route,
  });

  final String routeId;
  final ShuttleRoute? route;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SeatSelectionBloc>()..add(LoadSeats(routeId)),
      child: _SeatSelectionView(routeId: routeId, route: route),
    );
  }
}

class _SeatSelectionView extends StatefulWidget {
  const _SeatSelectionView({
    required this.routeId,
    this.route,
  });

  final String routeId;
  final ShuttleRoute? route;

  @override
  State<_SeatSelectionView> createState() => _SeatSelectionViewState();
}

class _SeatSelectionViewState extends State<_SeatSelectionView> {
  final _passengerController = TextEditingController();

  @override
  void dispose() {
    _passengerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          route != null
              ? '${route.origin} → ${route.destination}'
              : 'Select Seats',
        ),
      ),
      body: BlocConsumer<SeatSelectionBloc, SeatSelectionState>(
        listener: (context, state) {
          if (state.status == SeatSelectionStatus.booked &&
              state.confirmedBooking != null) {
            context.goNamed(
              AppRoutes.bookingConfirmationName,
              extra: state.confirmedBooking,
            );
          } else if (state.status == SeatSelectionStatus.error &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state.status == SeatSelectionStatus.loading &&
              state.seats.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == SeatSelectionStatus.error && state.seats.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.errorMessage ?? 'Unable to load seats.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context
                          .read<SeatSelectionBloc>()
                          .add(LoadSeats(widget.routeId)),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final selectedCount = state.selectedSeatNumbers.length;
          final pricePerSeat = route?.pricePerSeat ?? 0;
          final total = selectedCount * pricePerSeat;
          final isSubmitting = state.status == SeatSelectionStatus.submitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeatGridWidget(
                  seats: state.seats,
                  selectedSeatNumbers: state.selectedSeatNumbers,
                  onSeatTap: (seatNumber) => context
                      .read<SeatSelectionBloc>()
                      .add(ToggleSeat(seatNumber)),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passengerController,
                  decoration: const InputDecoration(
                    labelText: 'Passenger Name',
                    hintText: 'Enter full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedCount == 0
                                  ? 'No seats selected'
                                  : 'Seats: ${(state.selectedSeatNumbers.toList()..sort()).join(', ')}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            if (route != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Total: \$${total.toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          context.read<SeatSelectionBloc>().add(
                                ConfirmSeatBooking(
                                  routeId: widget.routeId,
                                  passengerName: _passengerController.text,
                                ),
                              );
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Confirm Booking'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
