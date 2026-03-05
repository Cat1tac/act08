import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/playing_card.dart';

class CardRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // CREATE ──────────────────────────────────────────────────────────────────
  Future<int> insertCard(PlayingCard card) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert('cards', card.toMap());
    } catch (e) {
      throw Exception('Failed to insert card: $e');
    }
  }

  // READ ────────────────────────────────────────────────────────────────────
  Future<List<PlayingCard>> getAllCards() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query('cards', orderBy: 'suit ASC, card_name ASC');
      return maps.map((m) => PlayingCard.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Failed to fetch cards: $e');
    }
  }

  Future<List<PlayingCard>> getCardsByFolderId(int folderId) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        'cards',
        where: 'folder_id = ?',
        whereArgs: [folderId],
        orderBy: 'card_name ASC',
      );
      return maps.map((m) => PlayingCard.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Failed to fetch cards by folder: $e');
    }
  }

  Future<PlayingCard?> getCardById(int id) async {
    try {
      final db = await _dbHelper.database;
      final maps =
          await db.query('cards', where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return PlayingCard.fromMap(maps.first);
    } catch (e) {
      throw Exception('Failed to fetch card by id: $e');
    }
  }

  // SEARCH ──────────────────────────────────────────────────────────────────
  Future<List<PlayingCard>> searchCards(String query) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        'cards',
        where: 'card_name LIKE ? OR suit LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'suit ASC, card_name ASC',
      );
      return maps.map((m) => PlayingCard.fromMap(m)).toList();
    } catch (e) {
      throw Exception('Failed to search cards: $e');
    }
  }

  // UPDATE ──────────────────────────────────────────────────────────────────
  Future<int> updateCard(PlayingCard card) async {
    try {
      final db = await _dbHelper.database;
      return await db.update(
        'cards',
        card.toMap(),
        where: 'id = ?',
        whereArgs: [card.id],
      );
    } catch (e) {
      throw Exception('Failed to update card: $e');
    }
  }

  // DELETE ──────────────────────────────────────────────────────────────────
  Future<int> deleteCard(int id) async {
    try {
      final db = await _dbHelper.database;
      return await db.delete('cards', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw Exception('Failed to delete card: $e');
    }
  }

  // COUNT ───────────────────────────────────────────────────────────────────
  Future<int> getCardCountByFolder(int folderId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) AS count FROM cards WHERE folder_id = ?',
        [folderId],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw Exception('Failed to count cards: $e');
    }
  }

  // MOVE ────────────────────────────────────────────────────────────────────
  Future<int> moveCardToFolder(int cardId, int newFolderId) async {
    try {
      final db = await _dbHelper.database;
      return await db.update(
        'cards',
        {'folder_id': newFolderId},
        where: 'id = ?',
        whereArgs: [cardId],
      );
    } catch (e) {
      throw Exception('Failed to move card: $e');
    }
  }
}
