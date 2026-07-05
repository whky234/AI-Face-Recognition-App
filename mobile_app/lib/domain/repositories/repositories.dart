import '../entities/entities.dart';

abstract class AuthRepository {
  Future<AdminEntity> login(String username, String password);
  Future<void> ensureDefaultAdmin();
}

abstract class UserRepository {
  Future<UserEntity> registerUser({
    required String employeeId,
    required String name,
    required String department,
    String? email,
    String? phone,
    required List<List<double>> encodings,
    required List<String> imagePaths,
  });
  Future<List<UserEntity>> getAllUsers();
  Future<void> deleteUser(String userId);
  Future<List<Map<String, dynamic>>> getKnownFacesCache();
  Future<bool> employeeIdExists(String employeeId);
}

abstract class AttendanceRepository {
  Future<AttendanceEntity> markAttendance({
    required MatchResultEntity match,
    required String imagePath,
  });
  Future<bool> existsForToday(String userId);
  Future<DashboardStats> getDashboardStats();
  Future<List<AttendanceEntity>> getByDateRange(DateTime start, DateTime end);
  Future<List<AttendanceEntity>> getUserHistory(String userId);
}

abstract class SettingsRepository {
  Future<Map<String, dynamic>> getSettings();
  Future<void> saveSettings(Map<String, dynamic> settings);
}
