import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';

class ShuttleRouteModel extends ShuttleRoute {
  const ShuttleRouteModel({
    required super.id,
    required super.busNumber,
    required super.origin,
    required super.destination,
    required super.departureTime,
    required super.arrivalTime,
    required super.pricePerSeat,
    required super.totalSeats,
    required super.availableSeats,
  });

  factory ShuttleRouteModel.fromJson(Map<String, dynamic> json) {
    return ShuttleRouteModel(
      id: json['id'] as String,
      busNumber: json['busNumber'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      departureTime: DateTime.parse(json['departureTime'] as String),
      arrivalTime: DateTime.parse(json['arrivalTime'] as String),
      pricePerSeat: (json['pricePerSeat'] as num).toDouble(),
      totalSeats: json['totalSeats'] as int,
      availableSeats: json['availableSeats'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'busNumber': busNumber,
      'origin': origin,
      'destination': destination,
      'departureTime': departureTime.toIso8601String(),
      'arrivalTime': arrivalTime.toIso8601String(),
      'pricePerSeat': pricePerSeat,
      'totalSeats': totalSeats,
      'availableSeats': availableSeats,
    };
  }

  ShuttleRouteModel copyWith({int? availableSeats}) {
    return ShuttleRouteModel(
      id: id,
      busNumber: busNumber,
      origin: origin,
      destination: destination,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      pricePerSeat: pricePerSeat,
      totalSeats: totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
    );
  }
}
