import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../../../injection.dart';
import '../../../core/services/face_recognition_service.dart';
import '../../blocs/attendance/attendance_bloc.dart';
import '../../widgets/camera_preview_widget.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final _faceService = sl<FaceRecognitionService>();
  bool _processing = false;
  String _cameraStatus = '';

  Future<void> _onFrame(InputImage? input, List<int> bytes, int w, int h) async {
    if (!mounted || _processing) return;
    _processing = true;
    try {
      double? leftEye;
      double? rightEye;
      Offset? nose;

      if (!kIsWeb && input != null) {
        try {
          final faces = await _faceService.detectFaces(input);
          if (faces.length == 1) {
            final face = faces.first;
            leftEye = face.leftEyeOpenProbability;
            rightEye = face.rightEyeOpenProbability;
            final noseLandmark = face.landmarks[FaceLandmarkType.noseBase];
            if (noseLandmark != null) {
              nose = Offset(
                noseLandmark.position.x.toDouble(),
                noseLandmark.position.y.toDouble(),
              );
            }
          }
        } catch (_) {
          // ML Kit unavailable — server still matches the face image
        }
      }

      if (!mounted) return;
      context.read<AttendanceBloc>().add(AttendanceFrameProcessed(
            imageBytes: bytes,
            leftEyeOpen: leftEye,
            rightEyeOpen: rightEye,
            noseTip: nose,
          ));
    } finally {
      _processing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: BlocConsumer<AttendanceBloc, AttendanceState>(
        listener: (context, state) {
          if (state is AttendanceMarked) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Attendance marked: ${state.record.userName} '
                  '(${(state.record.confidence * 100).toStringAsFixed(0)}%)',
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          var status = 'Ready';
          var label = '';
          if (state is AttendanceReady) {
            status = state.statusMessage;
          } else if (state is AttendanceProcessing) {
            status = state.statusMessage;
            label = state.label;
          } else if (state is AttendanceMarked) {
            status = 'Marked: ${state.record.userName}';
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Face Attendance',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                kIsWeb
                    ? 'Look at the camera and hold still until matched.'
                    : 'Look at the camera. Blink and move your head slightly.',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Stack(
                        children: [
                          CameraPreviewWidget(
                            onFrame: _onFrame,
                            autoStartCapture: true,
                            processEveryMs: 800,
                            onError: (msg) => setState(() => _cameraStatus = msg),
                          ),
                          if (label.isNotEmpty)
                            Positioned(
                              bottom: 16,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(label,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Status',
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 12),
                              Text(status),
                              if (_cameraStatus.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  _cameraStatus,
                                  style: const TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                              const Spacer(),
                              Text(
                                kIsWeb
                                    ? 'Green = matched\nOrange = unknown\nHold still to mark'
                                    : 'Green = matched\nOrange = unknown\nBlink + move head to verify',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
