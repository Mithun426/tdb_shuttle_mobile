/// Exception thrown by [MockShuttleApi] to simulate network or server failures.
class MockNetworkException implements Exception {
  const MockNetworkException(this.message, {this.statusCode = 503});

  final String message;
  final int statusCode;

  @override
  String toString() => 'MockNetworkException($statusCode): $message';
}

/// Exception thrown when a booking or cancellation violates business rules.
class MockApiBusinessException implements Exception {
  const MockApiBusinessException(this.message);

  final String message;

  @override
  String toString() => 'MockApiBusinessException: $message';
}

class ApiRoute {
  const ApiRoute({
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
}

class ApiTrip {
  const ApiTrip({
    required this.id,
    required this.routeId,
    required this.busNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.totalSeats,
    required this.availableSeats,
    required this.bookedSeatNumbers,
  });

  final String id;
  final String routeId;
  final String busNumber;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final int totalSeats;
  final int availableSeats;
  final Set<String> bookedSeatNumbers;

  bool get isFull => availableSeats <= 0;

  bool hasDeparted(DateTime now) => departureTime.isBefore(now);

  ApiTrip copyWith({
    int? availableSeats,
    Set<String>? bookedSeatNumbers,
  }) {
    return ApiTrip(
      id: id,
      routeId: routeId,
      busNumber: busNumber,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      totalSeats: totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      bookedSeatNumbers: bookedSeatNumbers ?? this.bookedSeatNumbers,
    );
  }
}

class CreateBookingRequest {
  const CreateBookingRequest({
    required this.tripId,
    required this.pilgrimName,
    required this.phone,
    required this.numberOfSeats,
    this.seatNumbers,
    this.idempotencyKey,
  });

  final String tripId;
  final String pilgrimName;
  final String phone;
  final int numberOfSeats;
  final List<String>? seatNumbers;
  final String? idempotencyKey;
}

enum ApiBookingStatus { confirmed, cancelled }

class ApiBooking {
  const ApiBooking({
    required this.id,
    required this.tripId,
    required this.routeId,
    required this.routeName,
    required this.busNumber,
    required this.departureTime,
    required this.pilgrimName,
    required this.phone,
    required this.numberOfSeats,
    required this.seatNumbers,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String tripId;
  final String routeId;
  final String routeName;
  final String busNumber;
  final DateTime departureTime;
  final String pilgrimName;
  final String phone;
  final int numberOfSeats;
  final List<String> seatNumbers;
  final double totalPrice;
  final ApiBookingStatus status;
  final DateTime createdAt;

  ApiBooking copyWith({ApiBookingStatus? status}) {
    return ApiBooking(
      id: id,
      tripId: tripId,
      routeId: routeId,
      routeName: routeName,
      busNumber: busNumber,
      departureTime: departureTime,
      pilgrimName: pilgrimName,
      phone: phone,
      numberOfSeats: numberOfSeats,
      seatNumbers: seatNumbers,
      totalPrice: totalPrice,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
