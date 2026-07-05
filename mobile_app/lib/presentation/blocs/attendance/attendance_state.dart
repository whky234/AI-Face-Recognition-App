part of 'attendance_bloc.dart';

sealed class AttendanceState extends Equatable {
  const AttendanceState();
  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

class AttendanceReady extends AttendanceState {
  const AttendanceReady({required this.knownCount, required this.statusMessage});
  final int knownCount;
  final String statusMessage;
  @override
  List<Object?> get props => [knownCount, statusMessage];
}

class AttendanceProcessing extends AttendanceState {
  const AttendanceProcessing({
    required this.statusMessage,
    required this.label,
    required this.boxColor,
    this.matchName,
    this.confidence,
  });

  final String statusMessage;
  final String label;
  final String boxColor;
  final String? matchName;
  final double? confidence;

  @override
  List<Object?> get props => [statusMessage, label, boxColor];
}

class AttendanceMarked extends AttendanceState {
  const AttendanceMarked(this.record);
  final AttendanceEntity record;
  @override
  List<Object?> get props => [record];
}
