import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectorService {
  late final FaceDetector _faceDetector;

  FaceDetectorService() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableClassification: true,
        enableLandmarks: true,
      ),
    );
  }

  /// Detect all faces
  Future<List<Face>> detectFaces(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);

    return await _faceDetector.processImage(inputImage);
  }

  /// Detect first face only
  Future<Face?> detectSingleFace(File imageFile) async {
    final faces = await detectFaces(imageFile);

    if (faces.isEmpty) {
      return null;
    }

    return faces.first;
  }

  Future<void> dispose() async {
    await _faceDetector.close();
  }
}
