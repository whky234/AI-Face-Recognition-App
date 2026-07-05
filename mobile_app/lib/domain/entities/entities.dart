import 'package:equatable/equatable.dart';

class AdminEntity extends Equatable {
  const AdminEntity({
    required this.id,
    required this.username,
    required this.passwordHash,
  });

  final String id;
  final String username;
  final String passwordHash;

  @override
  List<Object?> get props => [id, username];
}

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.department,
    this.email,
    this.phone,
    this.imagePath,
    required this.createdAt,
  });

  final String id;
  final String employeeId;
  final String name;
  final String department;
  final String? email;
  final String? phone;
  final String? imagePath;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, employeeId, name];
}

class FaceEncodingEntity extends Equatable {
  const FaceEncodingEntity({
    required this.id,
    required this.userId,
    required this.embedding,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final List<double> embedding;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, userId];
}

class AttendanceEntity extends Equatable {
  const AttendanceEntity({
    required this.id,
    required this.userId,
    required this.attendanceDate,
    required this.checkInTime,
    required this.confidence,
    this.imagePath,
    this.userName,
    this.employeeId,
    this.department,
  });

  final String id;
  final String userId;
  final DateTime attendanceDate;
  final DateTime checkInTime;
  final double confidence;
  final String? imagePath;
  final String? userName;
  final String? employeeId;
  final String? department;

  @override
  List<Object?> get props => [id, userId, attendanceDate];
}

class DashboardStats extends Equatable {
  const DashboardStats({
    required this.totalUsers,
    required this.presentToday,
    required this.absentToday,
  });

  final int totalUsers;
  final int presentToday;
  final int absentToday;

  @override
  List<Object?> get props => [totalUsers, presentToday, absentToday];
}

class MatchResultEntity extends Equatable {
  const MatchResultEntity({
    required this.userId,
    required this.employeeId,
    required this.name,
    required this.confidence,
    required this.distance,
    required this.isMatch,
    required this.canMark,
  });

  final String userId;
  final String employeeId;
  final String name;
  final double confidence;
  final double distance;
  final bool isMatch;
  final bool canMark;

  @override
  List<Object?> get props => [userId, confidence, isMatch];
}
