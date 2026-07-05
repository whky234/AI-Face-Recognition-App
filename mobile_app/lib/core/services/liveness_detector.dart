import 'dart:ui';

import 'dart:math';

/// Anti-spoofing: blink, head movement, texture checks.
class LivenessDetector {
  LivenessDetector({
    this.requireBlink = true,
    this.requireHeadMovement = true,
    this.minBlinks = 1,
    this.livenessFrames = 15,
    this.textureMin = 50.0,
  });

  final bool requireBlink;
  final bool requireHeadMovement;
  final int minBlinks;
  final int livenessFrames;
  final double textureMin;

  int _frameCount = 0;
  int _blinkCount = 0;
  int _closedFrames = 0;
  final List<Offset> _nosePositions = [];

  void reset() {
    _frameCount = 0;
    _blinkCount = 0;
    _closedFrames = 0;
    _nosePositions.clear();
  }

  LivenessState process({
    required double? leftEyeOpen,
    required double? rightEyeOpen,
    required Offset? noseTip,
    required double textureVariance,
  }) {
    _frameCount++;

    if (leftEyeOpen != null && rightEyeOpen != null) {
      final ear = (leftEyeOpen + rightEyeOpen) / 2;
      if (ear < 0.4) {
        _closedFrames++;
      } else {
        if (_closedFrames >= 2) _blinkCount++;
        _closedFrames = 0;
      }
    }

    if (noseTip != null) {
      _nosePositions.add(noseTip);
      if (_nosePositions.length > 30) _nosePositions.removeAt(0);
    }

    final textureOk = textureVariance >= textureMin;
    final blinkOk = !requireBlink || _blinkCount >= minBlinks;
    var headOk = !requireHeadMovement;
    if (requireHeadMovement && _nosePositions.length >= 5) {
      final xs = _nosePositions.map((p) => p.dx);
      final ys = _nosePositions.map((p) => p.dy);
      headOk = (xs.reduce(max) - xs.reduce(min)) >= 8 ||
          (ys.reduce(max) - ys.reduce(min)) >= 8;
    }
    final framesOk = _frameCount >= livenessFrames;

    final isLive = textureOk && blinkOk && headOk && framesOk;
    String message;
    if (!textureOk) {
      message = 'Possible spoof — use live face';
    } else if (!blinkOk) {
      message = 'Blink to verify ($_blinkCount/$minBlinks)';
    } else if (!headOk) {
      message = 'Move your head slightly';
    } else if (!framesOk) {
      message = 'Hold still ($_frameCount/$livenessFrames)';
    } else {
      message = 'Liveness verified';
    }

    return LivenessState(
      isLive: isLive,
      message: message,
      blinkCount: _blinkCount,
    );
  }
}

class LivenessState {
  LivenessState({
    required this.isLive,
    required this.message,
    required this.blinkCount,
  });

  final bool isLive;
  final String message;
  final int blinkCount;
}
