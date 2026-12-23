/// Base exception thrown by data sources.
class ServerException implements Exception {
  const ServerException([this.message = 'A server error occurred.']);

  final String message;

  @override
  String toString() => 'ServerException: $message';
}

class NotFoundException implements Exception {
  const NotFoundException([this.message = 'Requested resource was not found.']);

  final String message;

  @override
  String toString() => 'NotFoundException: $message';
}

class SeatUnavailableException implements Exception {
  const SeatUnavailableException([
    this.message = 'One or more selected seats are no longer available.',
  ]);

  final String message;

  @override
  String toString() => 'SeatUnavailableException: $message';
}
