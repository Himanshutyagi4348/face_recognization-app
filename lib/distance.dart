import 'dart:math';

class FaceDistance {
  /// Calculates Euclidean distance between two face embeddings.
  /// Smaller distance = more similar faces.
  static double euclideanDistance(
    List<double> embedding1,
    List<double> embedding2,
  ) {
    if (embedding1.length != embedding2.length) {
      throw Exception("Embedding sizes do not match.");
    }

    double sum = 0.0;

    for (int i = 0; i < embedding1.length; i++) {
      sum += pow(embedding1[i] - embedding2[i], 2).toDouble();
    }

    return sqrt(sum);
  }

  /// Returns true if the embeddings belong to the same person.
  ///
  /// Typical threshold for MobileFaceNet:
  /// 0.8 - 1.2 (depends on your model)
  static bool isMatch(
    List<double> embedding1,
    List<double> embedding2, {
    double threshold = 1.0,
  }) {
    final distance = euclideanDistance(embedding1, embedding2);
    return distance < threshold;
  }

  /// Returns the calculated distance.
  static double compare(List<double> embedding1, List<double> embedding2) {
    return euclideanDistance(embedding1, embedding2);
  }
}
