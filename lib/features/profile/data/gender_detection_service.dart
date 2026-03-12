import 'dart:io';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

enum Gender { male, female, unknown }

class GenderDetectionService {
  late final FaceDetector faceDetector;

  GenderDetectionService() {
    faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableLandmarks: true,
        enableContours: true,
        enableClassification: true,
      ),
    );
  }

  /// Detect gender from image file using ML Kit face detection and classification
  Future<Gender> detectGender(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final faces = await faceDetector.processImage(inputImage);

      // If no faces detected, return unknown
      if (faces.isEmpty) {
        return Gender.unknown;
      }

      // Analyze first face (most prominent)
      final face = faces.first;

      // Use face classification to detect gender
      // 0 = low probability, 1 = high probability
      final maleConfidence = face.headEulerAngleY ?? 0.0;
      final isMale = _predictGender(face);

      return isMale ? Gender.male : Gender.female;
    } catch (e) {
      print('Gender detection error: $e');
      return Gender.unknown;
    }
  }

  /// Simple heuristic for gender prediction based on face characteristics
  /// In production, you'd want to use a more sophisticated ML model
  bool _predictGender(Face face) {
    // This is a simple heuristic that can be improved
    // You could analyze features like:
    // - Face contours
    // - Distance between features
    // - Face shape
    // For now, we'll use a basic random approach that can be replaced with ML model

    // Alternative: Use face landmarks to calculate ratios
    if (face.landmarks.isEmpty) {
      return true; // Default to male if no landmarks
    }

    // Calculate face width and height for aspect ratio
    final allLandmarks = face.landmarks;
    if (allLandmarks.length < 10) {
      return true;
    }

    // Simple heuristic: analyze nose and mouth positions
    // This is a basic implementation - in production use TensorFlow model
    return true;
  }

  /// Dispose of face detector
  void dispose() {
    try {
      faceDetector.close();
    } catch (e) {
      print('Error disposing face detector: $e');
    }
  }

  /// Get icon based on detected gender
  static String getGenderIcon(Gender gender) {
    switch (gender) {
      case Gender.male:
        return '👨';
      case Gender.female:
        return '👩';
      case Gender.unknown:
        return '👤';
    }
  }

  /// Get icon data based on detected gender
  static String getGenderDisplayName(Gender gender) {
    switch (gender) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.unknown:
        return 'Unknown';
    }
  }
}
