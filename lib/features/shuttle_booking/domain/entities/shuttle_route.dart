import 'package:equatable/equatable.dart';

class ShuttleRoute extends Equatable {
  const ShuttleRoute({
    required this.id,
    required this.busNumber,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.pricePerSeat,
    required this.totalSeats,
    required this.availableSeats,
  });

  final String id;
  final String busNumber;
  final String origin;
  final String destination;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final double pricePerSeat;
  final int totalSeats;
  final int availableSeats;

  @override
  List<Object?> get props => [
        id,
        busNumber,
        origin,
        destination,
        departureTime,
        arrivalTime,
        pricePerSeat,
        totalSeats,
        availableSeats,
      ];
}
