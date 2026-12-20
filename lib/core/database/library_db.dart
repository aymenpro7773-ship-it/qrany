import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../quran/arabic_matcher.dart';

class LibraryDb {
  LibraryDb._();
  static final LibraryDb instance = LibraryDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final docsDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(docsDir.path, 'ayat_library_v2.db');
    if (!await File(dbPath).exists()) {
      final data = await rootBundle.load('assets/db/ayat_library.db');
      final bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }
    _db = await openDatabase(dbPath, readOnly: true);
    return _db!;
  }

  Future<Map<String, int>> getStats() async {
    final db = await database;
    final ayahs = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM ayahs')) ??
        0;
    final hadiths = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM hadiths')) ??
        0;
    final seerah = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM seerah_stations')) ??
        0;
    final sahabah = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM sahabah_stories')) ??
        0;
    return {
      'ayahs': ayahs,
      'hadiths': hadiths,
      'seerah': seerah,
      'sahabah': sahabah,
    };
  }

  Future<List<Map<String, dynamic>>> getSurahs() async {
    final db = await database;
    return db.query('surahs', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getAyahsBySurah(int surahId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT a.*, s.name AS surah_name
      FROM ayahs a
      JOIN surahs s ON s.id = a.surah_id
      WHERE a.surah_id = ?
      ORDER BY a.ayah_number ASC
    ''', [surahId]);
  }

  Future<List<Map<String, dynamic>>> getAyahsByPage(int page) async {
    final db = await database;
    return db.rawQuery('''
      SELECT a.*, s.name AS surah_name, s.revelation_type AS revelation_type
      FROM ayahs a
      JOIN surahs s ON s.id = a.surah_id
      WHERE a.page = ?
      ORDER BY a.id ASC
    ''', [page]);
  }

  Future<List<Map<String, dynamic>>> getAyahRange(
      int surahId, int fromAyah, int toAyah) async {
    final db = await database;
    return db.rawQuery('''
      SELECT a.*, s.name AS surah_name
      FROM ayahs a
      JOIN surahs s ON s.id = a.surah_id
      WHERE a.surah_id = ? AND a.ayah_number BETWEEN ? AND ?
      ORDER BY a.ayah_number ASC
    ''', [surahId, fromAyah, toAyah]);
  }

  Future<List<Map<String, dynamic>>> searchQuran(String query) async {
    final clean = ArabicQuranMatcher.normalize(query);
    if (clean.length < 2) return [];
    final db = await database;
    return db.rawQuery('''
      SELECT a.*, s.name AS surah_name
      FROM ayahs a
      JOIN surahs s ON s.id = a.surah_id
      WHERE a.text_clean LIKE ?
      LIMIT 80
    ''', ['%$clean%']);
  }

  Future<Map<String, String>> getGharibForPage(int page) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT g.surah_id, g.ayah_number, g.word, g.meaning
      FROM gharib_words g
      JOIN ayahs a ON a.surah_id = g.surah_id AND a.ayah_number = g.ayah_number
      WHERE a.page = ?
    ''', [page]);
    final map = <String, String>{};
    for (final r in rows) {
      map['${r['surah_id']}|${r['ayah_number']}|${r['word']}'] =
          r['meaning'] as String;
    }
    return map;
  }

  Future<Map<String, String>> getGharibForSurah(int surahId) async {
    final db = await database;
    final rows = await db.query(
      'gharib_words',
      where: 'surah_id = ?',
      whereArgs: [surahId],
    );
    final map = <String, String>{};
    for (final r in rows) {
      map['${r['ayah_number']}|${r['word']}'] = r['meaning'] as String;
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getNamesOfAllah() async {
    final db = await database;
    return db.query('names_of_allah', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getHadithBooksSummary() async {
    final db = await database;
    return db.rawQuery('''
      SELECT book_key, book_name, COUNT(*) AS total_count
      FROM hadiths
      GROUP BY book_key, book_name
      ORDER BY MIN(id) ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> queryHadiths({
    required String bookKey,
    String search = '',
    int limit = 40,
    int offset = 0,
  }) async {
    final db = await database;
    final clean = ArabicQuranMatcher.normalize(search);
    if (clean.isEmpty) {
      return db.query(
        'hadiths',
        where: 'book_key = ?',
        whereArgs: [bookKey],
        orderBy: 'id ASC',
        limit: limit,
        offset: offset,
      );
    }
    return db.query(
      'hadiths',
      where: 'book_key = ? AND text_clean LIKE ?',
      whereArgs: [bookKey, '%$clean%'],
      orderBy: 'id ASC',
      limit: limit,
      offset: offset,
    );
  }

  Future<List<String>> getAdhkarCategories() async {
    final db = await database;
    final rows = await db.rawQuery(
        'SELECT DISTINCT category FROM adhkar ORDER BY MIN(id) ASC');
    return rows.map((r) => r['category'] as String).toList();
  }

  Future<List<Map<String, dynamic>>> getAdhkarByCategory(String category) async {
    final db = await database;
    return db.query(
      'adhkar',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getTadabburItems() async {
    final db = await database;
    return db.query('tadabbur_items', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getMoodItems() async {
    final db = await database;
    return db.query('mood_items', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getSeerahStations() async {
    final db = await database;
    return db.query('seerah_stations', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getSahabahStories({String? category}) async {
    final db = await database;
    if (category == null || category == 'الكل') {
      return db.query('sahabah_stories', orderBy: 'id ASC');
    }
    return db.query(
      'sahabah_stories',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id ASC',
    );
  }
}
