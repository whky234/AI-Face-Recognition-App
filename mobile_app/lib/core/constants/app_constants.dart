class AppConstants {
  static const appName = 'FaceMatch Attendance';
  static const defaultAdminUsername = 'admin';
  static const defaultAdminPassword = 'admin123';
  static const minFaceSamples = 10;
  static const maxFaceSamples = 10;
  static const faceMatchTolerance = 0.50;
  static const confidenceThreshold = 0.50;
  static const blurThreshold = 25.0;
  static const faceStabilityFrames = 5;
  static const livenessFrames = 15;
  static const minBlinks = 1;

  static const hiveBoxUsers = 'users_box';
  static const hiveBoxEncodings = 'encodings_box';
  static const hiveBoxAttendance = 'attendance_box';
  static const hiveBoxAdmin = 'admin_box';
  static const hiveBoxSettings = 'settings_box';
}
