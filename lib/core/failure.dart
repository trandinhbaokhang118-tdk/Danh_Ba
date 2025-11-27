/// Basic failure abstraction for domain layer
abstract class Failure {
  final String message;
  final Object? cause;
  const Failure(this.message, {this.cause});
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message, {Object? cause})
    : super(message, cause: cause);
}

class AuthFailure extends Failure {
  const AuthFailure(String message, {Object? cause})
    : super(message, cause: cause);
}

class StorageFailure extends Failure {
  const StorageFailure(String message, {Object? cause})
    : super(message, cause: cause);
}
