class ServerException implements Exception {
  final String message;
  const ServerException({this.message = 'Server error'});
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({this.message = 'No internet connection'});
}

class AuthException implements Exception {
  final String message;
  const AuthException({required this.message});
}

class CacheException implements Exception {
  final String message;
  const CacheException({this.message = 'Cache error'});
}

class StorageException implements Exception {
  final String message;
  const StorageException({this.message = 'Storage error'});
}
