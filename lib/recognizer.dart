import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';


class Recognizer {
  static final Recognizer instance = Recognizer._();

  Recognizer._();

  Interpreter? _interpreter;

  bool get isLoaded => _interpreter != null;

  /// Load the TFLite model
 Future<void> loadModel() async {
    if (_interpreter != null) return;

    try {
      final options = InterpreterOptions();
      options.threads = 2;

      _interpreter = await Interpreter.fromAsset(
        'assets/mobilefacenet.tflite',
        options: options,
      );

      print("✅ MobileFaceNet Loaded");
      print("Input Tensor : ${_interpreter!.getInputTensor(0).shape}");
      print("Output Tensor: ${_interpreter!.getOutputTensor(0).shape}");
    } catch (e) {
      print("❌ Model loading failed: $e");
      rethrow;
    }
  }

  /// Generate face embedding
  Future<List<double>> getEmbedding(img.Image image) async {
    if (_interpreter == null) {
      throw Exception("Recognizer not initialized. Call loadModel().");
    }

    // Ensure correct input size
    final resized = img.copyResize(image, width: 112, height: 112);

    // Input tensor: [1,112,112,3]
    final input = List.generate(
      1,
      (_) => List.generate(
        112,
        (y) => List.generate(112, (x) {
          final pixel = resized.getPixel(x, y);

          final r = (pixel.r.toDouble() - 127.5) / 127.5;
          final g = (pixel.g.toDouble() - 127.5) / 127.5;
          final b = (pixel.b.toDouble() - 127.5) / 127.5;

          return [r, g, b];
        }),
      ),
    );

    // Read output tensor shape
    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final embeddingSize = outputShape.last;

    final output = List.generate(1, (_) => List.filled(embeddingSize, 0.0));

    _interpreter!.run(input, output);

    return List<double>.from(output.first);
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
