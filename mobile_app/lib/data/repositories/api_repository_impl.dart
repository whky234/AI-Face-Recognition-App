import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/api_client.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<void> ensureDefaultAdmin() async {}

  @override
  Future<AdminEntity> login(String username, String password) async {
    try {
      final data = await _client.login(username, password);
      return AdminEntity(
        id: 'api',
        username: data['username'] as String? ?? username,
        passwordHash: '',
      );
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AuthException(detail?.toString() ?? e.message ?? 'Login failed');
    }
  }
}

class ApiUserRepository implements UserRepository {
  ApiUserRepository(this._client);

  final ApiClient _client;

  @override
  Future<UserEntity> registerUser({
    required String employeeId,
    required String name,
    required String department,
    String? email,
    String? phone,
    required List<List<double>> encodings,
    required List<String> imagePaths,
  }) async {
    return registerUserWithImages(
      employeeId: employeeId,
      name: name,
      department: department,
      email: email,
      phone: phone,
      imagesBase64: imagePaths,
    );
  }

  Future<UserEntity> registerUserWithImages({
    required String employeeId,
    required String name,
    required String department,
    String? email,
    String? phone,
    required List<String> imagesBase64,
  }) async {
    try {
      final data = await _client.registerUser(
        employeeId: employeeId,
        name: name,
        department: department,
        email: email,
        phone: phone,
        imagesBase64: imagesBase64,
      );
      return _userFromJson(data);
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AppException(detail?.toString() ?? e.message ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> validateSample(String imageBase64) async {
    return _client.validateSample(imageBase64);
  }

  @override
  Future<List<UserEntity>> getAllUsers() async {
    try {
      final rows = await _client.listUsers();
      return rows.map(_userFromJson).toList();
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AppException(detail?.toString() ?? e.message ?? 'Failed to load users');
    }
  }

  Future<UserEntity> updateUser({
    required String userId,
    String? employeeId,
    String? name,
    String? department,
    String? email,
    String? phone,
  }) async {
    try {
      final data = await _client.updateUser(
        userId: int.parse(userId),
        employeeId: employeeId,
        name: name,
        department: department,
        email: email,
        phone: phone,
      );
      return _userFromJson(data);
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AppException(detail?.toString() ?? e.message ?? 'Update failed');
    }
  }

  UserEntity _userFromJson(Map<String, dynamic> data) {
    return UserEntity(
      id: '${data['id']}',
      employeeId: data['employee_id'] as String,
      name: data['name'] as String,
      department: data['department'] as String,
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await _client.deleteUser(int.parse(userId));
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AppException(detail?.toString() ?? e.message ?? 'Delete failed');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getKnownFacesCache() async => [];

  @override
  Future<bool> employeeIdExists(String employeeId) async => false;
}

class ApiAttendanceRepository implements AttendanceRepository {
  ApiAttendanceRepository(this._client);

  final ApiClient _client;

  Future<AttendanceProcessResult> processAttendanceFrame({
    required List<int> imageBytes,
    required bool livenessVerified,
  }) async {
    try {
      final data = await _client.processAttendance(
        imageBase64: ApiClient.bytesToBase64(imageBytes),
        livenessVerified: livenessVerified,
      );
      return AttendanceProcessResult.fromJson(data);
    } on DioException catch (e) {
      final detail = e.response?.data?['detail'];
      throw AppException(detail?.toString() ?? e.message ?? 'Request failed');
    }
  }

  @override
  Future<AttendanceEntity> markAttendance({
    required MatchResultEntity match,
    required String imagePath,
  }) async {
    throw UnsupportedError('Use processAttendanceFrame with Python API');
  }

  @override
  Future<bool> existsForToday(String userId) async => false;

  @override
  Future<DashboardStats> getDashboardStats() async {
    final data = await _client.dashboardStats();
    return DashboardStats(
      totalUsers: data['total_users'] as int,
      presentToday: data['present_today'] as int,
      absentToday: data['absent_today'] as int,
    );
  }

  @override
  Future<List<AttendanceEntity>> getByDateRange(DateTime start, DateTime end) async => [];

  @override
  Future<List<AttendanceEntity>> getUserHistory(String userId) async => [];
}

class ApiReportRepository {
  ApiReportRepository(this._client);

  final ApiClient _client;

  Future<List<AttendanceEntity>> getReports(String type) async {
    final records = await _client.getReports(type);
    return records.map((r) {
      return AttendanceEntity(
        id: '${r['id']}',
        userId: '${r['user_id']}',
        attendanceDate: DateTime.parse(r['attendance_date'] as String),
        checkInTime: DateTime.parse(r['check_in_time'] as String),
        confidence: (r['confidence'] as num).toDouble(),
        employeeId: r['employee_id'] as String?,
        userName: r['name'] as String?,
        department: r['department'] as String?,
      );
    }).toList();
  }
}

class ApiSettingsRepository implements SettingsRepository {
  @override
  Future<Map<String, dynamic>> getSettings() async => {
        'tolerance': 0.5,
        'confidence': 0.5,
        'darkTheme': true,
        'requireBlink': true,
      };

  @override
  Future<void> saveSettings(Map<String, dynamic> settings) async {}
}

class AttendanceProcessResult {
  AttendanceProcessResult({
    required this.status,
    required this.message,
    this.match,
    this.attendanceId,
  });

  factory AttendanceProcessResult.fromJson(Map<String, dynamic> json) {
    MatchResultEntity? match;
    final m = json['match'];
    if (m is Map) {
      match = MatchResultEntity(
        userId: '${m['user_id']}',
        employeeId: m['employee_id'] as String,
        name: m['name'] as String,
        confidence: (m['confidence'] as num).toDouble(),
        distance: (m['distance'] as num).toDouble(),
        isMatch: m['is_match'] as bool,
        canMark: m['can_mark'] as bool,
      );
    }
    return AttendanceProcessResult(
      status: json['status'] as String,
      message: json['message'] as String,
      match: match,
      attendanceId: json['attendance_id'] as int?,
    );
  }

  final String status;
  final String message;
  final MatchResultEntity? match;
  final int? attendanceId;
}
