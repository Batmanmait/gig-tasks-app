/// Errors that the UI can show to the user as-is.
class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

const genericErrorMessage = 'Something went wrong. Please try again.';

String messageFromError(Object? error) =>
    error is Failure ? error.message : genericErrorMessage;
