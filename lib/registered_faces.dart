import 'dart:io';
import 'package:flutter/material.dart';

import 'face_db.dart';

class RegisteredFacesScreen extends StatefulWidget {
  const RegisteredFacesScreen({super.key});

  @override
  State<RegisteredFacesScreen> createState() => _RegisteredFacesScreenState();
}

class _RegisteredFacesScreenState extends State<RegisteredFacesScreen> {
  List<Map<String, dynamic>> faces = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFaces();
  }

  Future<void> _loadFaces() async {
    final data = await FaceDB.getFaces();

    setState(() {
      faces = data;
      loading = false;
    });
  }

  Future<void> _deleteFace(int id) async {
    await FaceDB.deleteFace(id);
    _loadFaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1f4037),
      appBar: AppBar(
        title: const Text("Registered Faces"),
        backgroundColor: const Color(0xFF1f4037),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : faces.isEmpty
          ? const Center(
              child: Text(
                "No faces registered",
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              itemCount: faces.length,
              itemBuilder: (context, index) {
                final face = faces[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(face['imagePath']),
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(face['name']),
                    subtitle: Text("ID: ${face['id']}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteFace(face['id']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
