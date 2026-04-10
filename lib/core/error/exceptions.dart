class DatabaseException implements Exception {
  final String message;
  const DatabaseException(this.message);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);
}

class CalendarException implements Exception {
  final String message;
  const CalendarException(this.message);
}

class SyncException implements Exception {
  final String message;
  const SyncException(this.message);
}
