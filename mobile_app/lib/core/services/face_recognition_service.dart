import 'dart:math';
import 'dart:typed_data';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

import '../constants/app_constants.dart';

/// Face detection, embedding extraction, and matching using ML Kit.
class FaceRecognitionService {
  FaceRecognitionService() {
    _detector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,
        enableLandmarks: true,
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.1,
      ),
    );
  }

  late final FaceDetector _detector;

  Future<List<Face>> detectFaces(InputImage image) => _detector.processImage(image);

  /// Build 128-d embedding from face landmarks + bounding box features.
  List<double> extractEmbedding(Face face, int imageWidth, int imageHeight) {
    final embedding = List<double>.filled(128, 0);
    var idx = 0;

    void addPoint(Point<int>? p) {
      if (p == null || idx >= 124) return;
      embedding[idx++] = p.x / imageWidth;
      embedding[idx++] = p.y / imageHeight;
    }

    for (final type in FaceLandmarkType.values) {
      addPoint(face.landmarks[type]?.position);
    }

    final box = face.boundingBox;
    embedding[124] = box.left / imageWidth;
    embedding[125] = box.top / imageHeight;
    embedding[126] = box.width / imageWidth;
    embedding[127] = box.height / imageHeight;

    return _normalize(embedding);
  }

  List<double> _normalize(List<double> v) {
    final norm = sqrt(v.fold<double>(0, (s, x) => s + x * x));
    if (norm == 0) return v;
    return v.map((x) => x / norm).toList();
  }

  double euclideanDistance(List<double> a, List<double> b) {
    var sum = 0.0;
    final len = min(a.length, b.length);
    for (var i = 0; i < len; i++) {
      final d = a[i] - b[i];
      sum += d * d;
    }
    return sqrt(sum);
  }

  double distanceToConfidence(double distance, double tolerance) {
    if (distance <= 0) return 1.0;
    if (distance >= tolerance) return 0.0;
    return 1.0 - (distance / tolerance);
  }

  MatchCandidate? matchAgainstKnown(
    List<double> unknown,
    List<Map<String, dynamic>> knownUsers, {
    double tolerance = AppConstants.faceMatchTolerance,
    double confidenceThreshold = AppConstants.confidenceThreshold,
  }) {
    MatchCandidate? best;

    for (final entry in knownUsers) {
      final encodings = (entry['encodings'] as List<List<double>>);
      if (encodings.isEmpty) continue;

      var minDistance = double.infinity;
      for (final enc in encodings) {
        final d = euclideanDistance(unknown, enc);
        if (d < minDistance) minDistance = d;
      }

      final isMatch = minDistance <= tolerance;
      final confidence = distanceToConfidence(minDistance, tolerance);
      final canMark = isMatch && confidence >= confidenceThreshold;

      if (isMatch) {
        final candidate = MatchCandidate(
          userId: entry['userId'] as String,
          employeeId: entry['employeeId'] as String,
          name: entry['name'] as String,
          confidence: confidence,
          distance: minDistance,
          isMatch: true,
          canMark: canMark,
        );
        if (best == null || candidate.distance < best.distance) {
          best = candidate;
        }
      }
    }
    return best;
  }

  bool isWellLit(Uint8List bytes, {int width = 640, int height = 480}) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return true;
    var total = 0.0;
    final pixels = decoded.width * decoded.height;
    for (var y = 0; y < decoded.height; y += 4) {
      for (var x = 0; x < decoded.width; x += 4) {
        final p = decoded.getPixel(x, y);
        total += (p.r + p.g + p.b) / 3;
      }
    }
    final brightness = total / (pixels / 16);
    return brightness >= 60 && brightness <= 220;
  }

  double laplacianVariance(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return 100;
    final gray = img.grayscale(decoded);
    var sum = 0.0;
    var sumSq = 0.0;
    var count = 0;
    for (var y = 1; y < gray.height - 1; y++) {
      for (var x = 1; x < gray.width - 1; x++) {
        final c = gray.getPixel(x, y).r.toDouble();
        final lap = (-4 * c +
                gray.getPixel(x - 1, y).r +
                gray.getPixel(x + 1, y).r +
                gray.getPixel(x, y - 1).r +
                gray.getPixel(x, y + 1).r)
            .abs();
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }
    if (count == 0) return 0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean);
  }

  void dispose() => _detector.close();

  /// Decode JPEG/PNG dimensions from captured bytes.
  (int width, int height)? imageSize(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    return (decoded.width, decoded.height);
  }

  /// Laplacian variance on face bounding box (not full frame).
  double faceSharpness(Uint8List bytes, Face face) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return 0;
    final gray = img.grayscale(decoded);
    final box = face.boundingBox;
    var left = box.left.floor().clamp(0, gray.width - 2);
    var top = box.top.floor().clamp(0, gray.height - 2);
    var right = box.right.ceil().clamp(left + 2, gray.width);
    var bottom = box.bottom.ceil().clamp(top + 2, gray.height);

    var sum = 0.0;
    var sumSq = 0.0;
    var count = 0;
    for (var y = top + 1; y < bottom - 1; y++) {
      for (var x = left + 1; x < right - 1; x++) {
        final c = gray.getPixel(x, y).r.toDouble();
        final lap = (-4 * c +
                gray.getPixel(x - 1, y).r +
                gray.getPixel(x + 1, y).r +
                gray.getPixel(x, y - 1).r +
                gray.getPixel(x, y + 1).r)
            .abs();
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }
    if (count == 0) return 0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean);
  }

  /// Mean brightness on face region.
  bool isFaceWellLit(Uint8List bytes, Face face) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return true;
    final box = face.boundingBox;
    var left = box.left.floor().clamp(0, decoded.width - 1);
    var top = box.top.floor().clamp(0, decoded.height - 1);
    var right = box.right.ceil().clamp(left + 1, decoded.width);
    var bottom = box.bottom.ceil().clamp(top + 1, decoded.height);

    var total = 0.0;
    var count = 0;
    for (var y = top; y < bottom; y += 2) {
      for (var x = left; x < right; x += 2) {
        final p = decoded.getPixel(x, y);
        total += (p.r + p.g + p.b) / 3;
        count++;
      }
    }
    if (count == 0) return true;
    final brightness = total / count;
    return brightness >= 50 && brightness <= 230;
  }
}

class MatchCandidate {
  MatchCandidate({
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
}
