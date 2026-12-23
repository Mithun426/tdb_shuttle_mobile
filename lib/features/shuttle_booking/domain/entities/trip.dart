import 'package:equatable/equatable.dart';

class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.routeId,
    required this.routeName,
    required this.busNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.pricePerSeat,
    required this.totalSeats,
    required this.availableSeats,
  });

  final String id;
  final String routeId;
  final String routeName;
  final String busNumber;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final double pricePerSeat;
  final int totalSeats;
  final int availableSeats;

  bool get isFull => availableSeats <= 0;

  bool hasDeparted(DateTime now) => departureTime.isBefore(now);

  bool canBook(DateTime now) => !isFull && !hasDeparted(now);

  @override
  List<Object?> get props => [
        id,
        routeId,
        routeName,
        busNumber,
        departureTime,
        arrivalTime,
        pricePerSeat,
        totalSeats,
        availableSeats,
      ];
}
