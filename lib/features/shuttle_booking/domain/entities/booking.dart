import 'package:equatable/equatable.dart';

enum BookingStatus { confirmed, cancelled }

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.routeId,
    required this.busNumber,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.seatNumbers,
    required this.passengerName,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String routeId;
  final String busNumber;
  final String origin;
  final String destination;
  final DateTime departureTime;
  final List<String> seatNumbers;
  final String passengerName;
  final double totalPrice;
  final BookingStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        routeId,
        busNumber,
        origin,
        destination,
        departureTime,
        seatNumbers,
        passengerName,
        totalPrice,
        status,
        createdAt,
      ];
}
