import 'dart:convert';

class EmbeddingUtils {
  // convert List<double> → String
  static String embeddingToString(List<double> e) {
    return jsonEncode(e);
  }

  // SAFE conversion String → List<double>
  static List<double> stringToEmbedding(String data) {
    try {
      final decoded = jsonDecode(data);

      if (decoded is List) {
        return decoded.map((e) {
          if (e is int) return e.toDouble();
          if (e is double) return e;
          return double.tryParse(e.toString()) ?? 0.0;
        }).toList();
      }
    } catch (_) {}

    return [];
  }

  static List<double> normalize(List<double> e) {
    final magnitude = e.fold(0.0, (p, c) => p + c * c);
    final norm = magnitude == 0 ? 1.0 : magnitude;

    return e.map((x) => x / norm).toList();
  }
}
