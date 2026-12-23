import 'package:equatable/equatable.dart';

/// Base failure type returned across domain/repository boundaries.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'A server error occurred.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested resource was not found.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input provided.']);
}

class SeatUnavailableFailure extends Failure {
  const SeatUnavailableFailure([
    super.message = 'One or more selected seats are no longer available.',
  ]);
}
