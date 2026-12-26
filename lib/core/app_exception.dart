class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DuplicateTrackCodeException extends AppException {
  const DuplicateTrackCodeException() : super('Энэ трак код бүртгэлтэй байна');
}
