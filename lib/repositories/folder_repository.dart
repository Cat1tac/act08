import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/folder.dart';

class FolderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // CREATE ──────────────────────────────────────────────────────────────────
  Future<int> insertFolder(Folder folder) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert('folders', folder.toMap());
    } catch (e) {
      throw Exception('Failed to insert folder: $e');
    }
  }

  // READ ────────────────────────────────────────────────────────────────────
  Future<List<Folder>> getAllFolders() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query('folders', orderBy: 'folder_name ASC');
      return maps.map((m) => Folder.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Failed to fetch folders: $e');
    }
  }

  Future<Folder?> getFolderById(int id) async {
    try {
      final db = await _dbHelper.database;
      final maps =
          await db.query('folders', where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return Folder.fromMap(maps.first);
    } catch (e) {
      throw Exception('Failed to fetch folder by id: $e');
    }
  }

  // UPDATE ──────────────────────────────────────────────────────────────────
  Future<int> updateFolder(Folder folder) async {
    try {
      final db = await _dbHelper.database;
      return await db.update(
        'folders',
        folder.toMap(),
        where: 'id = ?',
        whereArgs: [folder.id],
      );
    } catch (e) {
      throw Exception('Failed to update folder: $e');
    }
  }

  // DELETE ──────────────────────────────────────────────────────────────────
  Future<int> deleteFolder(int id) async {
    try {
      final db = await _dbHelper.database;
      // ON DELETE CASCADE will remove associated cards automatically
      return await db.delete('folders', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw Exception('Failed to delete folder: $e');
    }
  }

  // COUNT ───────────────────────────────────────────────────────────────────
  Future<int> getFolderCount() async {
    try {
      final db = await _dbHelper.database;
      final result =
          await db.rawQuery('SELECT COUNT(*) AS count FROM folders');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw Exception('Failed to count folders: $e');
    }
  }
}
