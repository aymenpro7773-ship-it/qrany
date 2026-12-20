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
    final dbPath = p.join(docsDir.path, 'ayat_library_v3.db');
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
    final topics = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM quran_topics')) ??
        0;
    final chapters = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM prophet_chapters')) ??
        0;
    return {
      'ayahs': ayahs,
      'hadiths': hadiths,
      'topics': topics,
      'prophet_chapters': chapters,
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
      LIMIT 120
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

  Future<List<Map<String, dynamic>>> getAyahsForMood(
      String keywordsPipe, String featuredCsv) async {
    final db = await database;
    final results = <Map<String, dynamic>>[];
    final seenIds = <int>{};

    // 1. Featured ayahs first (format "94:5,94:6")
    for (final pair in featuredCsv.split(',')) {
      final parts = pair.trim().split(':');
      if (parts.length == 2) {
        final s = int.tryParse(parts[0]);
        final a = int.tryParse(parts[1]);
        if (s != null && a != null) {
          final rows = await db.rawQuery('''
            SELECT a.*, s.name AS surah_name
            FROM ayahs a
            JOIN surahs s ON s.id = a.surah_id
            WHERE a.surah_id = ? AND a.ayah_number = ?
          ''', [s, a]);
          for (final r in rows) {
            final id = r['id'] as int;
            if (seenIds.add(id)) results.add(r);
          }
        }
      }
    }

    // 2. Dynamic search across ALL 6,236 ayahs using mood keywords
    final kws = keywordsPipe
        .split('|')
        .map((k) => ArabicQuranMatcher.normalize(k))
        .where((k) => k.length >= 2)
        .toList();
    if (kws.isNotEmpty) {
      final whereClause = kws.map((_) => 'a.text_clean LIKE ?').join(' OR ');
      final args = kws.map((k) => '%$k%').toList();
      final rows = await db.rawQuery('''
        SELECT a.*, s.name AS surah_name
        FROM ayahs a
        JOIN surahs s ON s.id = a.surah_id
        WHERE $whereClause
        LIMIT 120
      ''', args);
      for (final r in rows) {
        final id = r['id'] as int;
        if (seenIds.add(id)) results.add(r);
      }
    }
    return results;
  }

  Future<List<Map<String, dynamic>>> getQuranTopics({String search = ''}) async {
    final db = await database;
    if (search.trim().isEmpty) {
      return db.rawQuery('''
        SELECT t.*, s.name AS surah_name, s.start_page AS surah_page
        FROM quran_topics t
        JOIN surahs s ON s.id = t.surah_id
        ORDER BY t.id ASC
        LIMIT 200
      ''');
    }
    return db.rawQuery('''
      SELECT t.*, s.name AS surah_name, s.start_page AS surah_page
      FROM quran_topics t
      JOIN surahs s ON s.id = t.surah_id
      WHERE t.title LIKE ?
      ORDER BY t.id ASC
      LIMIT 150
    ''', ['%${search.trim()}%']);
  }

  Future<List<Map<String, dynamic>>> getAsbabNuzul({String search = ''}) async {
    final db = await database;
    if (search.trim().isEmpty) {
      return db.query('asbab_nuzul', orderBy: 'id ASC');
    }
    return db.query(
      'asbab_nuzul',
      where: 'text_ar LIKE ? OR category LIKE ?',
      whereArgs: ['%$search%', '%$search%'],
      orderBy: 'id ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getProphetsList() async {
    final db = await database;
    return db.rawQuery('''
      SELECT prophet_id, prophet_name, prophet_order, COUNT(*) AS chapter_count
      FROM prophet_chapters
      GROUP BY prophet_id, prophet_name, prophet_order
      ORDER BY prophet_order ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> getProphetChapters(String prophetId) async {
    final db = await database;
    return db.query(
      'prophet_chapters',
      where: 'prophet_id = ?',
      whereArgs: [prophetId],
      orderBy: 'chapter_num ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getNamesOfAllah() async {
    final db = await database;
    return db.query('names_of_allah', orderBy: 'id ASC');
  }

  Future<List<Map<String, dynamic>>> getPrayers() async {
    final db = await database;
    return db.query('prayers', orderBy: 'id ASC');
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
