import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

class SeatGridWidget extends StatelessWidget {
  const SeatGridWidget({
    super.key,
    required this.seats,
    required this.selectedSeatNumbers,
    required this.onSeatTap,
  });

  final List<Seat> seats;
  final Set<String> selectedSeatNumbers;
  final ValueChanged<String> onSeatTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final seatsByRow = <int, List<Seat>>{};
    for (final seat in seats) {
      seatsByRow.putIfAbsent(seat.row, () => []).add(seat);
    }
    final sortedRows = seatsByRow.keys.toList()..sort();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendItem(
              color: colorScheme.surfaceContainerHighest,
              label: 'Available',
              borderColor: colorScheme.outline,
            ),
            const SizedBox(width: 16),
            _LegendItem(
              color: colorScheme.primary,
              label: 'Selected',
            ),
            const SizedBox(width: 16),
            _LegendItem(
              color: colorScheme.errorContainer,
              label: 'Booked',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.directions_bus_filled,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Driver',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final rowNumber in sortedRows) ...[
                _buildRow(context, seatsByRow[rowNumber]!),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, List<Seat> rowSeats) {
    final sorted = List<Seat>.from(rowSeats)
      ..sort((a, b) => a.column.compareTo(b.column));

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < sorted.length; i++) ...[
          if (i == 2) const SizedBox(width: 28),
          _SeatTile(
            seat: sorted[i],
            isSelected: selectedSeatNumbers.contains(sorted[i].seatNumber),
            onTap: () => onSeatTap(sorted[i].seatNumber),
          ),
          if (i < sorted.length - 1 && i != 1) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    required this.seat,
    required this.isSelected,
    required this.onTap,
  });

  final Seat seat;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Color backgroundColor;
    final Color foregroundColor;
    final BorderSide border;

    if (!seat.isAvailable) {
      backgroundColor = colorScheme.errorContainer;
      foregroundColor = colorScheme.onErrorContainer;
      border = BorderSide.none;
    } else if (isSelected) {
      backgroundColor = colorScheme.primary;
      foregroundColor = colorScheme.onPrimary;
      border = BorderSide.none;
    } else {
      backgroundColor = colorScheme.surfaceContainerHighest;
      foregroundColor = colorScheme.onSurface;
      border = BorderSide(color: colorScheme.outline);
    }

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: border,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: seat.isAvailable ? onTap : null,
        child: SizedBox(
          width: 52,
          height: 48,
          child: Center(
            child: Text(
              seat.seatNumber,
              style: theme.textTheme.labelLarge?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final String label;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: borderColor != null ? Border.all(color: borderColor!) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
