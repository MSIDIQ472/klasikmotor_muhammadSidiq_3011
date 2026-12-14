import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/motorcycle.dart';

/// Penyimpanan favorit di SQLite (W5).
///
/// Tabel favorites:
///   user_uid      TEXT    uid Firebase (favorit tiap akun terpisah)
///   page_key      TEXT    key artikel Wikipedia
///   page_id       INTEGER
///   title         TEXT
///   description   TEXT    boleh null
///   excerpt       TEXT
///   thumbnail_url TEXT    boleh null
///   created_at    INTEGER millisecondsSinceEpoch, untuk urutan
///   PRIMARY KEY (user_uid, page_key)
class DatabaseService {
  static const String _dbName = 'klasikmotor.db';
  static const int _dbVersion = 1;
  static const String _table = 'favorites';

  Database? _db;

  /// Membuka database sekali saja, lalu dipakai ulang.
  Future<Database> get _database async {
    final existing = _db;
    if (existing != null) return existing;

    final dbPath = join(await getDatabasesPath(), _dbName);
    final opened = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            user_uid      TEXT    NOT NULL,
            page_key      TEXT    NOT NULL,
            page_id       INTEGER NOT NULL,
            title         TEXT    NOT NULL,
            description   TEXT,
            excerpt       TEXT,
            thumbnail_url TEXT,
            created_at    INTEGER NOT NULL,
            PRIMARY KEY (user_uid, page_key)
          )
        ''');
      },
    );
    _db = opened;
    return opened;
  }

  /// TAMPIL: semua favorit milik [uid], terbaru di atas.
  Future<List<Motorcycle>> getFavorites(String uid) async {
    final db = await _database;
    final rows = await db.query(
      _table,
      where: 'user_uid = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(Motorcycle.fromMap).toList();
  }

  /// TAMBAH: menyimpan satu motor. Jika sudah ada, ditimpa (replace).
  Future<void> addFavorite(String uid, Motorcycle motorcycle) async {
    final db = await _database;
    await db.insert(_table, {
      ...motorcycle.toMap(),
      'user_uid': uid,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// HAPUS: menghapus satu motor dari favorit [uid].
  Future<void> removeFavorite(String uid, String pageKey) async {
    final db = await _database;
    await db.delete(
      _table,
      where: 'user_uid = ? AND page_key = ?',
      whereArgs: [uid, pageKey],
    );
  }

  /// HAPUS SEMUA: mengosongkan favorit milik [uid] saja.
  /// Favorit akun lain di perangkat yang sama tidak ikut terhapus.
  Future<void> removeAllFavorites(String uid) async {
    final db = await _database;
    await db.delete(_table, where: 'user_uid = ?', whereArgs: [uid]);
  }
}
