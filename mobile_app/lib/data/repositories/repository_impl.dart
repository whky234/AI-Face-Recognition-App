import 'package:bcrypt/bcrypt.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';
import '../datasources/hive_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._local);

  final HiveLocalDataSource _local;
  final _uuid = const Uuid();

  @override
  Future<void> ensureDefaultAdmin() async {
    if (_local.admin.isEmpty) {
      final hash = BCrypt.hashpw(
        AppConstants.defaultAdminPassword,
        BCrypt.gensalt(),
      );
      await _local.admin.put('default', {
        'id': _uuid.v4(),
        'username': AppConstants.defaultAdminUsername,
        'passwordHash': hash,
      });
    }
  }

  @override
  Future<AdminEntity> login(String username, String password) async {
    for (final key in _local.admin.keys) {
      final map = Map<String, dynamic>.from(_local.admin.get(key)!);
      if (map['username'] == username.trim()) {
        if (BCrypt.checkpw(password, map['passwordHash'] as String)) {
          return AdminEntity(
            id: map['id'] as String,
            username: map['username'] as String,
            passwordHash: map['passwordHash'] as String,
          );
        }
        throw AuthException('Invalid username or password');
      }
    }
    throw AuthException('Invalid username or password');
  }
}

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._local);

  final HiveLocalDataSource _local;
  final _uuid = const Uuid();

  @override
  Future<bool> employeeIdExists(String employeeId) async {
    for (final key in _local.users.keys) {
      final map = Map<String, dynamic>.from(_local.users.get(key)!);
      if (map['employeeId'] == employeeId.trim()) return true;
    }
    return false;
  }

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
    if (await employeeIdExists(employeeId)) {
      throw DuplicateUserException('Employee ID already registered');
    }
    if (encodings.length < AppConstants.minFaceSamples) {
      throw FaceDetectionException(
        'At least ${AppConstants.minFaceSamples} face samples required',
      );
    }

    final userId = _uuid.v4();
    final user = {
      'id': userId,
      'employeeId': employeeId.trim(),
      'name': name.trim(),
      'department': department.trim().isEmpty ? 'General' : department.trim(),
      'email': email?.trim(),
      'phone': phone?.trim(),
      'imagePath': imagePaths.isNotEmpty ? imagePaths.first : null,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _local.users.put(userId, user);

    for (var i = 0; i < encodings.length; i++) {
      final encId = _uuid.v4();
      await _local.encodings.put(encId, {
        'id': encId,
        'userId': userId,
        'embedding': encodings[i],
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    return UserEntity(
      id: userId,
      employeeId: user['employeeId'] as String,
      name: user['name'] as String,
      department: user['department'] as String,
      email: user['email'],
      phone: user['phone'],
      imagePath: user['imagePath'],
      createdAt: DateTime.parse(user['createdAt'] as String),
    );
  }

  @override
  Future<List<UserEntity>> getAllUsers() async {
    final list = <UserEntity>[];
    for (final key in _local.users.keys) {
      final map = Map<String, dynamic>.from(_local.users.get(key)!);
      list.add(_mapUser(map));
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<void> deleteUser(String userId) async {
    await _local.users.delete(userId);
    final toDelete = <dynamic>[];
    for (final key in _local.encodings.keys) {
      final map = Map<String, dynamic>.from(_local.encodings.get(key)!);
      if (map['userId'] == userId) toDelete.add(key);
    }
    for (final k in toDelete) {
      await _local.encodings.delete(k);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getKnownFacesCache() async {
    final users = await getAllUsers();
    final cache = <Map<String, dynamic>>[];
    for (final user in users) {
      final encodings = <List<double>>[];
      for (final key in _local.encodings.keys) {
        final map = Map<String, dynamic>.from(_local.encodings.get(key)!);
        if (map['userId'] == user.id) {
          encodings.add(List<double>.from(map['embedding'] as List));
        }
      }
      if (encodings.isNotEmpty) {
        cache.add({
          'userId': user.id,
          'employeeId': user.employeeId,
          'name': user.name,
          'encodings': encodings,
        });
      }
    }
    return cache;
  }

  UserEntity _mapUser(Map<String, dynamic> map) => UserEntity(
        id: map['id'] as String,
        employeeId: map['employeeId'] as String,
        name: map['name'] as String,
        department: map['department'] as String,
        email: map['email'] as String?,
        phone: map['phone'] as String?,
        imagePath: map['imagePath'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
      );
}

class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl(this._local, this._userRepo);

  final HiveLocalDataSource _local;
  final UserRepository _userRepo;
  final _uuid = const Uuid();

  @override
  Future<bool> existsForToday(String userId) async {
    final today = DateTime.now();
    for (final key in _local.attendance.keys) {
      final map = Map<String, dynamic>.from(_local.attendance.get(key)!);
      if (map['userId'] != userId) continue;
      final date = DateTime.parse(map['attendanceDate'] as String);
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<AttendanceEntity> markAttendance({
    required MatchResultEntity match,
    required String imagePath,
  }) async {
    if (!match.canMark) {
      throw FaceDetectionException('Match confidence too low');
    }
    if (await existsForToday(match.userId)) {
      throw DuplicateAttendanceException('Attendance already marked today');
    }

    final now = DateTime.now();
    final id = _uuid.v4();
    final record = {
      'id': id,
      'userId': match.userId,
      'attendanceDate': DateTime(now.year, now.month, now.day).toIso8601String(),
      'checkInTime': now.toIso8601String(),
      'confidence': match.confidence,
      'imagePath': imagePath,
    };
    await _local.attendance.put(id, record);

    final users = await _userRepo.getAllUsers();
    final user = users.firstWhere((u) => u.id == match.userId);

    return AttendanceEntity(
      id: id,
      userId: match.userId,
      attendanceDate: DateTime(now.year, now.month, now.day),
      checkInTime: now,
      confidence: match.confidence,
      imagePath: imagePath,
      userName: user.name,
      employeeId: user.employeeId,
      department: user.department,
    );
  }

  @override
  Future<DashboardStats> getDashboardStats() async {
    final users = await _userRepo.getAllUsers();
    final today = DateTime.now();
    var present = 0;
    final marked = <String>{};
    for (final key in _local.attendance.keys) {
      final map = Map<String, dynamic>.from(_local.attendance.get(key)!);
      final date = DateTime.parse(map['attendanceDate'] as String);
      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        marked.add(map['userId'] as String);
      }
    }
    present = marked.length;
    return DashboardStats(
      totalUsers: users.length,
      presentToday: present,
      absentToday: (users.length - present).clamp(0, users.length),
    );
  }

  @override
  Future<List<AttendanceEntity>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final users = await _userRepo.getAllUsers();
    final userMap = {for (final u in users) u.id: u};
    final list = <AttendanceEntity>[];

    for (final key in _local.attendance.keys) {
      final map = Map<String, dynamic>.from(_local.attendance.get(key)!);
      final date = DateTime.parse(map['attendanceDate'] as String);
      if (date.isBefore(start) || date.isAfter(end)) continue;
      final user = userMap[map['userId']];
      list.add(AttendanceEntity(
        id: map['id'] as String,
        userId: map['userId'] as String,
        attendanceDate: date,
        checkInTime: DateTime.parse(map['checkInTime'] as String),
        confidence: (map['confidence'] as num).toDouble(),
        imagePath: map['imagePath'] as String?,
        userName: user?.name,
        employeeId: user?.employeeId,
        department: user?.department,
      ));
    }
    list.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
    return list;
  }

  @override
  Future<List<AttendanceEntity>> getUserHistory(String userId) async {
    final end = DateTime.now().add(const Duration(days: 1));
    final all = await getByDateRange(DateTime(2000), end);
    return all.where((a) => a.userId == userId).toList();
  }
}

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._local);

  final HiveLocalDataSource _local;

  @override
  Future<Map<String, dynamic>> getSettings() async {
    final stored = _local.settings.get('app');
    if (stored == null) {
      return {
        'tolerance': AppConstants.faceMatchTolerance,
        'confidence': AppConstants.confidenceThreshold,
        'darkTheme': true,
        'requireBlink': true,
      };
    }
    return Map<String, dynamic>.from(stored);
  }

  @override
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _local.settings.put('app', settings);
  }
}
