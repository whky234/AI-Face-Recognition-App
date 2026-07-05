part of 'attendance_bloc.dart';

sealed class AttendanceEvent extends Equatable {
  const AttendanceEvent();
  @override
  List<Object?> get props => [];
}

class AttendanceInitRequested extends AttendanceEvent {
  const AttendanceInitRequested();
}

class AttendanceFrameProcessed extends AttendanceEvent {
  const AttendanceFrameProcessed({
    required this.imageBytes,
    this.leftEyeOpen,
    this.rightEyeOpen,
    this.noseTip,
  });

  final List<int> imageBytes;
  final double? leftEyeOpen;
  final double? rightEyeOpen;
  final Offset? noseTip;
}

class AttendanceResetRequested extends AttendanceEvent {
  const AttendanceResetRequested();
}
