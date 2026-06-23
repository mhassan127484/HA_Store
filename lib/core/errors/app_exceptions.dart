class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class CacheException extends AppException {
  const CacheException(super.message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server error']);
}
