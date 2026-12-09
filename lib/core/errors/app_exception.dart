/// Base exception for core infrastructure and domain errors.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() =>
      cause == null ? 'AppException: $message' : 'AppException: $message ($cause)';
}

/// Exception thrown during local file storage operations.
class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

/// Exception thrown during permission or biometric operations.
class SecurityException extends AppException {
  const SecurityException(super.message, {super.cause});
}

