import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class FaceDB {
  static Database? _database;

  // ===========================
  // INIT DATABASE
  // ===========================
  static Future<Database> _getDB() async {
    if (_database != null) return _database!;

    final path = join(await getDatabasesPath(), "faces.db");

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE faces(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            embedding TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute("DROP TABLE IF EXISTS faces");

        await db.execute('''
          CREATE TABLE faces(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            imagePath TEXT NOT NULL,
            embedding TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  // ===========================
  // INSERT FACE
  // ===========================
  static Future<int> insertFace({
    required String name,
    required String imagePath,
    required List<double> embedding,
  }) async {
    final db = await _getDB();

    return await db.insert("faces", {
      "name": name,
      "imagePath": imagePath,
      "embedding": jsonEncode(embedding),
    });
  }

  // ===========================
  // GET ALL FACES
  // ===========================
  static Future<List<Map<String, dynamic>>> getFaces() async {
    final db = await _getDB();
    return await db.query("faces", orderBy: "name ASC");
  }

  // ===========================
  // GET FACE BY ID
  // ===========================
  static Future<Map<String, dynamic>?> getFace(int id) async {
    final db = await _getDB();

    final result = await db.query(
      "faces",
      where: "id = ?",
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  // ===========================
  // DELETE FACE
  // ===========================
  static Future<void> deleteFace(int id) async {
    final db = await _getDB();

    await db.delete("faces", where: "id = ?", whereArgs: [id]);
  }

  // ===========================
  // DELETE ALL FACES
  // ===========================
  static Future<void> deleteAllFaces() async {
    final db = await _getDB();
    await db.delete("faces");
  }

  // ===========================
  // CLOSE DB
  // ===========================
  static Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
