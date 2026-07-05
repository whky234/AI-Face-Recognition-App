import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/liveness_detector.dart';
import '../../../data/repositories/api_repository_impl.dart';
import '../../../domain/entities/entities.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  AttendanceBloc(this._apiAttendanceRepo) : super(const AttendanceInitial()) {
    on<AttendanceInitRequested>(_onInit);
    on<AttendanceFrameProcessed>(_onFrame);
    on<AttendanceResetRequested>(_onReset);
  }

  final ApiAttendanceRepository _apiAttendanceRepo;

  final LivenessDetector _liveness = LivenessDetector();
  int _matchStableCount = 0;
  bool _markedToday = false;

  Future<void> _onInit(
    AttendanceInitRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());
    _liveness.reset();
    _matchStableCount = 0;
    _markedToday = false;
    emit(const AttendanceReady(
      knownCount: 1,
      statusMessage: 'Connected to Python API — look at the camera',
    ));
  }

  Future<void> _onFrame(
    AttendanceFrameProcessed event,
    Emitter<AttendanceState> emit,
  ) async {
    if (_markedToday) {
      emit(const AttendanceProcessing(
        statusMessage: 'Already marked today',
        label: 'Done',
        boxColor: 'green',
      ));
      return;
    }

    emit(const AttendanceProcessing(
      statusMessage: 'Scanning face...',
      label: '',
      boxColor: 'none',
    ));

    final hasLandmarks =
        event.leftEyeOpen != null && event.noseTip != null;
    var sendLiveness = false;

    if (hasLandmarks) {
      final liveness = _liveness.process(
        leftEyeOpen: event.leftEyeOpen,
        rightEyeOpen: event.rightEyeOpen,
        noseTip: event.noseTip,
        textureVariance: 100,
      );
      sendLiveness = liveness.isLive &&
          _matchStableCount >= AppConstants.faceStabilityFrames;
    } else {
      // Web / no ML Kit landmarks: stable server match is enough
      sendLiveness =
          _matchStableCount >= AppConstants.faceStabilityFrames;
    }

    try {
      final result = await _apiAttendanceRepo.processAttendanceFrame(
        imageBytes: event.imageBytes,
        livenessVerified: sendLiveness,
      );

      if (result.status == 'marked' || result.status == 'duplicate') {
        _markedToday = true;
      } else if (result.match?.canMark == true) {
        _matchStableCount++;
      } else if (result.match?.isMatch == true) {
        _matchStableCount = (_matchStableCount + 1).clamp(0, 20);
      } else {
        _matchStableCount = 0;
      }

      var label = result.match?.name ?? '';
      if (result.match != null) {
        label =
            '${result.match!.name} (${(result.match!.confidence * 100).toStringAsFixed(0)}%)';
      } else if (result.status == 'unknown') {
        label = 'Unknown';
      }

      var boxColor = 'orange';
      if (result.status == 'marked' || result.status == 'duplicate') {
        boxColor = 'green';
      } else if (result.match?.canMark == true) {
        boxColor = 'green';
      } else if (result.match != null) {
        boxColor = 'cyan';
      }

      if (result.status == 'marked' && result.match != null) {
        emit(AttendanceMarked(AttendanceEntity(
          id: '${result.attendanceId}',
          userId: result.match!.userId,
          attendanceDate: DateTime.now(),
          checkInTime: DateTime.now(),
          confidence: result.match!.confidence,
          userName: result.match!.name,
          employeeId: result.match!.employeeId,
        )));
        return;
      }

      var message = result.message;
      if (!hasLandmarks &&
          result.match?.canMark == true &&
          !sendLiveness &&
          result.status == 'matched') {
        message =
            'Face matched — hold still ($_matchStableCount/${AppConstants.faceStabilityFrames})';
      }

      emit(AttendanceProcessing(
        statusMessage: message,
        label: label,
        boxColor: boxColor,
        matchName: result.match?.name,
        confidence: result.match?.confidence,
      ));
    } catch (e) {
      emit(AttendanceProcessing(
        statusMessage: 'API error: $e',
        label: '',
        boxColor: 'none',
      ));
    }
  }

  void _onReset(AttendanceResetRequested event, Emitter<AttendanceState> emit) {
    _liveness.reset();
    _matchStableCount = 0;
    _markedToday = false;
    emit(const AttendanceReady(
      knownCount: 1,
      statusMessage: 'Ready',
    ));
  }
}
