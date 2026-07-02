import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'face_db.dart';
import 'face_cropper.dart';
import 'recognizer.dart';
import 'embedings_utils.dart';
import 'distance.dart';

class RecognitionScreen extends StatefulWidget {
  const RecognitionScreen({super.key});

  @override
  State<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends State<RecognitionScreen> {
  final ImagePicker picker = ImagePicker();

  File? imageFile;
  String result = "";

  late FaceDetector detector;
  List<Face> faces = [];

  bool modelLoaded = false;

  @override
  void initState() {
    super.initState();

    detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: true,
        enableContours: true,
      ),
    );

    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await Recognizer.instance.loadModel();
      modelLoaded = true;
    } catch (e) {
      debugPrint("Model error: $e");
    }
  }

  // FIX IMAGE ROTATION
  Future<File> _fix(File file) async {
    final bytes = await file.readAsBytes();
    final imgData = img.decodeImage(bytes);
    if (imgData == null) return file;

    final fixed = img.bakeOrientation(imgData);
    return await file.writeAsBytes(img.encodeJpg(fixed));
  }

  // CAMERA
  Future<void> _openCamera() async {
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked == null) return;

    imageFile = await _fix(File(picked.path));

    await _detectAndDraw();
  }

  // DETECT FACE
  Future<void> _detectAndDraw() async {
    if (imageFile == null) return;

    final input = InputImage.fromFile(imageFile!);
    faces = await detector.processImage(input);

    setState(() {});
  }

  // =========================
  // RECOGNIZE FUNCTION
  // =========================
  Future<void> _recognize() async {
    if (!modelLoaded || imageFile == null) return;

    final input = InputImage.fromFile(imageFile!);
    faces = await detector.processImage(input);

    if (faces.isEmpty) {
      _popup("❌ No face detected");
      return;
    }

    try {
      final crop = await FaceCropper.cropFace(imageFile!, faces.first);
      if (crop == null) {
        _popup("❌ Face crop failed");
        return;
      }

      final query = EmbeddingUtils.normalize(
        await Recognizer.instance.getEmbedding(crop),
      );

      final db = await FaceDB.getFaces();

      String bestName = "Unknown";
      double bestDist = 999;

      for (final f in db) {
        final emb = EmbeddingUtils.normalize(
          EmbeddingUtils.stringToEmbedding(f['embedding']),
        );

        if (emb.isEmpty) continue; // FIX invalid double crash

        final dist = FaceDistance.compare(query, emb);

        if (dist < bestDist) {
          bestDist = dist;
          bestName = f['name'];
        }
      }

      if (bestDist < 0.75) {
        _popup("✅ Face Registered\nName: $bestName");
      } else {
        _popup("❌ Face NOT Registered");
      }
    } catch (e) {
      _popup("Error: $e");
    }
  }

  void _popup(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Result"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    detector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1f4037), Color(0xFF99f2c8)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Face Recognition",
                  style: TextStyle(fontSize: 26, color: Colors.white),
                ),

                const SizedBox(height: 20),

                Container(
                  width: size * 0.8,
                  height: size * 0.8,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      if (imageFile != null)
                        Image.file(imageFile!, fit: BoxFit.cover)
                      else
                        const Center(child: Text("No Image")),

                      // 🔥 FACE BOX OVERLAY
                      if (faces.isNotEmpty)
                        CustomPaint(
                          size: Size.infinite,
                          painter: _FacePainter(faces),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _openCamera,
                  child: const Text("Open Camera"),
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: _recognize,
                  child: const Text("Recognize"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =========================
// FACE BOX PAINTER
// =========================
class _FacePainter extends CustomPainter {
  final List<Face> faces;

  _FacePainter(this.faces);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    for (final face in faces) {
      canvas.drawRect(face.boundingBox, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
