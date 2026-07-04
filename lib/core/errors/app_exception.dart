/// Base exception for all app-level errors.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Thrown when Supabase Auth operations fail.
class SynclyAuthException extends AppException {
  const SynclyAuthException(super.message);
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class ServerException extends AppException {
  const ServerException(super.message);
}
