import 'package:equatable/equatable.dart';

/// Base type for every failure the data layer can report to the upper layers.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// The server responded with a non-success status code or an invalid payload.
class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error. Please try again later.',
  ]);
}

/// No connection, DNS failure, timeout, etc.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message =
        'Unable to reach the server. Check your internet connection.',
  ]);
}

/// The response could not be parsed into the expected models.
class ParsingFailure extends Failure {
  const ParsingFailure([
    super.message = 'Received unexpected data from the server.',
  ]);
}

/// Deliberately injected failure (every Nth request) to exercise the error UI.
class SimulatedFailure extends Failure {
  const SimulatedFailure([
    super.message = 'Something went wrong while fetching users. Please retry.',
  ]);
}

/// Anything not covered above.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
