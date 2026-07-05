class AppException implements Exception {
  AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AuthException extends AppException {
  AuthException(super.message);
}

class FaceDetectionException extends AppException {
  FaceDetectionException(super.message);
}

class DuplicateAttendanceException extends AppException {
  DuplicateAttendanceException(super.message);
}

class DuplicateUserException extends AppException {
  DuplicateUserException(super.message);
}
