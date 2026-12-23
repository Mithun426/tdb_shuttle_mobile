import 'package:equatable/equatable.dart';

class ShuttleRoute extends Equatable {
  const ShuttleRoute({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.pricePerSeat,
    required this.estimatedDurationMinutes,
  });

  final String id;
  final String name;
  final String origin;
  final String destination;
  final double pricePerSeat;
  final int estimatedDurationMinutes;

  @override
  List<Object?> get props => [
        id,
        name,
        origin,
        destination,
        pricePerSeat,
        estimatedDurationMinutes,
      ];
}
