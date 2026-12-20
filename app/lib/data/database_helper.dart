import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/models.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'verbalith_core.db');

    if (!await File(dbPath).exists()) {
      await Directory(p.dirname(dbPath)).create(recursive: true);
      final data = await rootBundle.load('assets/db/core_vocab.db');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }

    return openDatabase(dbPath, version: 1);
  }

  Future<List<VocabEntry>> fetchEntries({
    String query = '',
    String? entryType,
    bool includeMature = false,
    int limit = 100,
  }) async {
    final db = await database;
    final trimmed = query.trim();

    List<Map<String, Object?>> rows;
    if (trimmed.isNotEmpty) {
      final ftsTerm = '${trimmed.replaceAll('"', '')}*';
      rows = await db.rawQuery(
        '''
        SELECT e.*
        FROM entries_fts f
        JOIN entries e ON e.rowid = f.rowid
        WHERE entries_fts MATCH ?
          AND (? = 1 OR e.is_mature = 0)
          ${entryType != null && entryType != 'all' ? 'AND e.entry_type = ?' : ''}
        LIMIT ?
        ''',
        [
          ftsTerm,
          includeMature ? 1 : 0,
          if (entryType != null && entryType != 'all') entryType,
          limit,
        ],
      );
    } else {
      final whereParts = <String>[];
      final args = <Object?>[];
      if (!includeMature) {
        whereParts.add('is_mature = 0');
      }
      if (entryType != null && entryType != 'all') {
        whereParts.add('entry_type = ?');
        args.add(entryType);
      }
      rows = await db.query(
        'entries',
        where: whereParts.isEmpty ? null : whereParts.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'headword COLLATE NOCASE ASC',
        limit: limit,
      );
    }

    final result = <VocabEntry>[];
    for (final row in rows) {
      final sensesRows = await db.query(
        'senses',
        where: 'entry_id = ?',
        whereArgs: [row['id']],
      );
      final senses = sensesRows.map(VocabSense.fromMap).toList();
      result.add(VocabEntry.fromMap(row, senses));
    }
    return result;
  }

  Future<List<VocabEntry>> fetchWordFamily(String lemmaId, String excludeId) async {
    final db = await database;
    final rows = await db.query(
      'entries',
      where: 'lemma_id = ? AND id != ?',
      whereArgs: [lemmaId, excludeId],
    );
    final result = <VocabEntry>[];
    for (final row in rows) {
      final sensesRows = await db.query('senses', where: 'entry_id = ?', whereArgs: [row['id']]);
      result.add(VocabEntry.fromMap(row, sensesRows.map(VocabSense.fromMap).toList()));
    }
    return result;
  }

  Future<String> exportJsonBackup() async {
    final db = await database;
    final cards = await db.query('user_cards');
    final decks = await db.query('decks');
    final tags = await db.query('card_tags');
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Verbalith',
      'schema_version': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'user_cards': cards,
      'decks': decks,
      'card_tags': tags,
    });
  }
}
