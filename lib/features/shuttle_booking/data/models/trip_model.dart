import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';

class TripModel extends Trip {
  const TripModel({
    required super.id,
    required super.routeId,
    required super.routeName,
    required super.busNumber,
    required super.departureTime,
    required super.arrivalTime,
    required super.pricePerSeat,
    required super.totalSeats,
    required super.availableSeats,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'] as String,
      routeId: json['routeId'] as String,
      routeName: json['routeName'] as String,
      busNumber: json['busNumber'] as String,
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
      'routeId': routeId,
      'routeName': routeName,
      'busNumber': busNumber,
      'departureTime': departureTime.toIso8601String(),
      'arrivalTime': arrivalTime.toIso8601String(),
      'pricePerSeat': pricePerSeat,
      'totalSeats': totalSeats,
      'availableSeats': availableSeats,
    };
  }
}
