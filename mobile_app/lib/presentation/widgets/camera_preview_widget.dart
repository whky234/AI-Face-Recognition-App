import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraPreviewWidget extends StatefulWidget {
  const CameraPreviewWidget({
    super.key,
    required this.onFrame,
    this.onReady,
    this.onError,
    this.processEveryMs = 1200,
    this.autoStartCapture = false,
  });

  final void Function(InputImage? input, List<int> bytes, int w, int h) onFrame;
  final VoidCallback? onReady;
  final void Function(String message)? onError;
  final int processEveryMs;
  final bool autoStartCapture;

  @override
  State<CameraPreviewWidget> createState() => CameraPreviewWidgetState();
}

class CameraPreviewWidgetState extends State<CameraPreviewWidget> {
  CameraController? _controller;
  Timer? _timer;
  bool _busy = false;
  bool _isReady = false;
  bool _captureStarted = false;
  String? _initError;

  bool get isReady => _isReady;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      if (!kIsWeb) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          _initError = 'Camera permission denied';
          if (mounted) setState(() {});
          widget.onError?.call(_initError!);
          return;
        }
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _initError = 'No camera found';
        if (mounted) setState(() {});
        widget.onError?.call(_initError!);
        return;
      }

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await _controller!.initialize();
      _isReady = true;
      if (mounted) {
        setState(() {});
        widget.onReady?.call();
        if (widget.autoStartCapture) {
          startCapture();
        }
      }
    } catch (e) {
      _initError = 'Camera error: $e';
      if (mounted) setState(() {});
      widget.onError?.call(_initError!);
    }
  }

  void startCapture() {
    if (!_isReady || _controller == null) {
      widget.onError?.call('Camera not ready yet. Wait a moment.');
      return;
    }
    if (_captureStarted) return;
    _captureStarted = true;
    _timer?.cancel();
    _captureFrame();
    _timer = Timer.periodic(
      Duration(milliseconds: widget.processEveryMs),
      (_) => _captureFrame(),
    );
  }

  void stopCapture() {
    _captureStarted = false;
    _timer?.cancel();
  }

  Future<void> _captureFrame() async {
    if (_controller == null || !_controller!.value.isInitialized || _busy) {
      return;
    }
    _busy = true;
    try {
      final file = await _controller!.takePicture();
      final bytes = await file.readAsBytes();
      final preview = _controller!.value.previewSize;
      final w = preview?.width.toInt() ?? 640;
      final h = preview?.height.toInt() ?? 480;

      InputImage? input;
      if (!kIsWeb) {
        input = InputImage.fromFilePath(file.path);
      }

      widget.onFrame(input, bytes, w, h);
    } catch (e) {
      widget.onError?.call('Capture failed: $e');
    } finally {
      _busy = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_initError!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    if (_controller == null || !_controller!.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: 4 / 3,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return AspectRatio(
      aspectRatio: _controller!.value.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CameraPreview(_controller!),
      ),
    );
  }
}
