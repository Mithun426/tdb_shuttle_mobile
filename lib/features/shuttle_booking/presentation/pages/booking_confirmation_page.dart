import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';

class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({
    super.key,
    this.booking,
  });

  final Booking? booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentBooking = booking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: currentBooking == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Booking details not found.'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.goNamed(AppRoutes.tripListName),
                      child: const Text('Back to Trips'),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 72,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Seat(s) Reserved!',
                    textAlign: TextAlign.center,
                    semanticsLabel: 'Seat(s) Reserved! Booking successful.',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailRow('Booking ID', currentBooking.id),
                          _DetailRow('Passenger', currentBooking.passengerName),
                          _DetailRow('Bus', currentBooking.busNumber),
                          _DetailRow(
                            'Route',
                            '${currentBooking.origin} → ${currentBooking.destination}',
                          ),
                          _DetailRow(
                            'Seats',
                            currentBooking.seatNumbers.join(', '),
                          ),
                          _DetailRow(
                            'Total Paid',
                            '₹${currentBooking.totalPrice.toStringAsFixed(0)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () => context.goNamed(AppRoutes.myBookingsName),
                    child: const Text('View My Bookings'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back to Trips'),
                  ),
                ],
              ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
