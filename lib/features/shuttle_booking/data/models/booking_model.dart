import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.routeId,
    required super.busNumber,
    required super.origin,
    required super.destination,
    required super.departureTime,
    required super.seatNumbers,
    required super.passengerName,
    required super.totalPrice,
    required super.status,
    required super.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      routeId: json['routeId'] as String,
      busNumber: json['busNumber'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      departureTime: DateTime.parse(json['departureTime'] as String),
      seatNumbers: List<String>.from(json['seatNumbers'] as List<dynamic>),
      passengerName: json['passengerName'] as String,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: BookingStatus.values.byName(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'routeId': routeId,
      'busNumber': busNumber,
      'origin': origin,
      'destination': destination,
      'departureTime': departureTime.toIso8601String(),
      'seatNumbers': seatNumbers,
      'passengerName': passengerName,
      'totalPrice': totalPrice,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  BookingModel copyWith({BookingStatus? status}) {
    return BookingModel(
      id: id,
      routeId: routeId,
      busNumber: busNumber,
      origin: origin,
      destination: destination,
      departureTime: departureTime,
      seatNumbers: seatNumbers,
      passengerName: passengerName,
      totalPrice: totalPrice,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
