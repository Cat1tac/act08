import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('card_organizer.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Enable foreign key support
    await db.execute('PRAGMA foreign_keys = ON');

    // Create Folders table
    await db.execute('''
      CREATE TABLE folders (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        folder_name TEXT NOT NULL,
        timestamp   TEXT NOT NULL
      )
    ''');

    // Create Cards table with foreign key + cascade delete
    await db.execute('''
      CREATE TABLE cards (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        card_name  TEXT NOT NULL,
        suit       TEXT NOT NULL,
        image_url  TEXT,
        folder_id  INTEGER NOT NULL,
        FOREIGN KEY (folder_id) REFERENCES folders (id)
          ON DELETE CASCADE
      )
    ''');

    await _prepopulateFolders(db);
    await _prepopulateCards(db);
  }

  Future<void> _prepopulateFolders(Database db) async {
    final suits = ['Hearts', 'Diamonds', 'Clubs', 'Spades'];
    for (final suit in suits) {
      await db.insert('folders', {
        'folder_name': suit,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> _prepopulateCards(Database db) async {
    final suits = ['Hearts', 'Diamonds', 'Clubs', 'Spades'];
    final ranks = [
      'Ace', '2', '3', '4', '5', '6', '7',
      '8', '9', '10', 'Jack', 'Queen', 'King',
    ];

    for (int folderIndex = 0; folderIndex < suits.length; folderIndex++) {
      final folderId = folderIndex + 1; // auto-increment starts at 1
      final suit = suits[folderIndex];
      for (final rank in ranks) {
        await db.insert('cards', {
          'card_name': rank,
          'suit': suit,
          'image_url': null, // No bundled assets; placeholder used in UI
          'folder_id': folderId,
        });
      }
    }
  }

  // ── Debug helper ──────────────────────────────────────────────────────────
  Future<void> printDatabaseContents() async {
    final db = await database;

    // ignore: avoid_print
    print('=== FOLDERS ===');
    final folders = await db.query('folders');
    for (final folder in folders) {
      // ignore: avoid_print
      print(folder);
    }

    // ignore: avoid_print
    print('\n=== CARDS ===');
    final cards = await db.query('cards');
    for (final card in cards) {
      // ignore: avoid_print
      print(card);
    }

    // ignore: avoid_print
    print('\n=== CARD COUNT BY FOLDER ===');
    final counts = await db.rawQuery(
      'SELECT f.folder_name, COUNT(c.id) AS card_count '
      'FROM folders f LEFT JOIN cards c ON f.id = c.folder_id '
      'GROUP BY f.id',
    );
    for (final count in counts) {
      // ignore: avoid_print
      print(count);
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) await db.close();
  }
}
