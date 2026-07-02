import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;

class FaceCropper {
  static Future<img.Image?> cropFace(File imageFile, Face face) async {
    final bytes = await imageFile.readAsBytes();

    final img.Image? image = img.decodeImage(bytes);

    if (image == null) return null;

    final box = face.boundingBox;

    int left = box.left.toInt().clamp(0, image.width - 1);
    int top = box.top.toInt().clamp(0, image.height - 1);

    int width = box.width.toInt();
    int height = box.height.toInt();

    if (left + width > image.width) {
      width = image.width - left;
    }

    if (top + height > image.height) {
      height = image.height - top;
    }

    if (width <= 0 || height <= 0) {
      return null;
    }

    final img.Image cropped = img.copyCrop(
      image,
      x: left,
      y: top,
      width: width,
      height: height,
    );

    final img.Image resized = img.copyResize(cropped, width: 112, height: 112);

    return resized;
  }

  static Future<File?> cropFaceToFile(File imageFile, Face face) async {
    final cropped = await cropFace(imageFile, face);

    if (cropped == null) return null;

    final file = File(
      "${imageFile.parent.path}/cropped_${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    await file.writeAsBytes(img.encodeJpg(cropped, quality: 100));

    return file;
  }
}
