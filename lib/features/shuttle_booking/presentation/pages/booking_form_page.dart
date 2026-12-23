import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:tdb_shuttle_mobile/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tdb_shuttle_mobile/core/di/injection_container.dart';
import 'package:tdb_shuttle_mobile/core/router/app_routes.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/booking_form/booking_form_bloc.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/booking_form/booking_form_event.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/presentation/bloc/booking_form/booking_form_state.dart';

class BookingFormPage extends StatelessWidget {
  const BookingFormPage({super.key, required this.tripId, this.trip});

  final String tripId;
  final Trip? trip;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BookingFormBloc>(),
      child: _BookingFormView(tripId: tripId, trip: trip),
    );
  }
}

class _BookingFormView extends StatefulWidget {
  const _BookingFormView({required this.tripId, this.trip});

  final String tripId;
  final Trip? trip;

  @override
  State<_BookingFormView> createState() => _BookingFormViewState();
}

class _BookingFormViewState extends State<_BookingFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');
  late final String _idempotencyKey =
      'booking-${DateTime.now().microsecondsSinceEpoch}-${identityHashCode(this)}';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _submit(Trip trip) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final seats = int.parse(_seatsController.text.trim());
    context.read<BookingFormBloc>().add(
      SubmitBooking(
        tripId: trip.id,
        pilgrimName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        numberOfSeats: seats,
        maxAvailableSeats: trip.availableSeats,
        idempotencyKey: _idempotencyKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final trip = widget.trip;
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.bookShuttleSeats)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Trip details not found.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.goNamed(AppRoutes.tripListName),
                  child: const Text('Back to Trips'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    final isBookable = trip.canBook(now);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookShuttleSeats)),
      body: BlocConsumer<BookingFormBloc, BookingFormState>(
        listener: (context, state) {
          if (state.status == BookingFormStatus.success &&
              state.confirmedBooking != null) {
            SemanticsService.sendAnnouncement(
              View.of(context),
              AppLocalizations.of(context)!.bookingSuccess,
              TextDirection.ltr,
            );
            context.pushReplacementNamed(
              AppRoutes.bookingConfirmationName,
              extra: state.confirmedBooking,
            );
          } else if (state.status == BookingFormStatus.failure &&
              state.errorMessage != null) {
            SemanticsService.sendAnnouncement(
              View.of(context),
              '${AppLocalizations.of(context)!.bookingError}: ${state.errorMessage}',
              TextDirection.ltr,
            );
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isSubmitting = state.status == BookingFormStatus.submitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.routeName,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${trip.busNumber} • Departure ${_formatTime(trip.departureTime)}',
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${trip.availableSeats} seats remaining • ₹${trip.pricePerSeat.toStringAsFixed(0)} / seat',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isBookable) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          trip.hasDeparted(now)
                              ? 'This trip has already departed and cannot be booked.'
                              : 'This trip is full and cannot be booked.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('pilgrim_name_field'),
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: l10n.pilgrimName,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    autofocus: true,
                    enabled: !isSubmitting && isBookable,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter pilgrim name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('pilgrim_phone_field'),
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: l10n.phoneNumber,
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ),
                    enabled: !isSubmitting && isBookable,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final digits = (value ?? '').replaceAll(
                        RegExp(r'\D'),
                        '',
                      );
                      if (digits.length < 7) {
                        return 'Enter a valid phone number (at least 7 digits).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('seat_count_field'),
                    controller: _seatsController,
                    decoration: InputDecoration(
                      labelText: l10n.numberOfSeats,
                      prefixIcon: const Icon(Icons.event_seat_outlined),
                    ),
                    enabled: !isSubmitting && isBookable,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      final count = int.tryParse((value ?? '').trim());
                      if (count == null || count < 1) {
                        return 'Enter at least 1 seat.';
                      }
                      if (count > trip.availableSeats) {
                        return 'Only ${trip.availableSeats} seats remaining.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('confirm_booking_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: (isSubmitting || !isBookable)
                        ? null
                        : () => _submit(trip),
                    child: isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.confirmBooking),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
