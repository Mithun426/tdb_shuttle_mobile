import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';

class ShuttleRouteModel extends ShuttleRoute {
  const ShuttleRouteModel({
    required super.id,
    required super.name,
    required super.origin,
    required super.destination,
    required super.pricePerSeat,
    required super.estimatedDurationMinutes,
  });

  factory ShuttleRouteModel.fromJson(Map<String, dynamic> json) {
    return ShuttleRouteModel(
      id: json['id'] as String,
      name: json['name'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      pricePerSeat: (json['pricePerSeat'] as num).toDouble(),
      estimatedDurationMinutes: json['estimatedDurationMinutes'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'origin': origin,
      'destination': destination,
      'pricePerSeat': pricePerSeat,
      'estimatedDurationMinutes': estimatedDurationMinutes,
    };
  }
}
