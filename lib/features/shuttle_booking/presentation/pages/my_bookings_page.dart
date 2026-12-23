import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/bookings/bookings_state.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingsBloc>()..add(const LoadBookings()),
      child: const _MyBookingsView(),
    );
  }
}

class _MyBookingsView extends StatelessWidget {
  const _MyBookingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(AppRoutes.routesName);
            }
          },
        ),
      ),
      body: BlocConsumer<BookingsBloc, BookingsState>(
        listener: (context, state) {
          if (state is BookingsLoaded && state.actionError != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.actionError!)),
              );
          }
        },
        builder: (context, state) {
          return switch (state) {
            BookingsInitial() || BookingsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            BookingsError(:final message) => Center(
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
                            .read<BookingsBloc>()
                            .add(const LoadBookings()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            BookingsLoaded(
              :final bookings,
              :final cancellingBookingId,
            ) =>
              bookings.isEmpty
                  ? const Center(child: Text('You have no bookings yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: bookings.length,
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        final isCancelled =
                            booking.status == BookingStatus.cancelled;
                        final isCancelling = cancellingBookingId == booking.id;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${booking.id} • ${booking.busNumber}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold),
                                    ),
                                    Chip(
                                      label: Text(
                                        booking.status.name.toUpperCase(),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${booking.origin} → ${booking.destination}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Passenger: ${booking.passengerName} • Seats: ${booking.seatNumbers.join(', ')}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Total: \$${booking.totalPrice.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                if (!isCancelled) ...[
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: cancellingBookingId != null
                                        ? null
                                        : () => context
                                            .read<BookingsBloc>()
                                            .add(CancelBookingRequested(
                                                booking.id)),
                                    child: isCancelling
                                        ? const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text('Cancel Booking'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          };
        },
      ),
    );
  }
}
