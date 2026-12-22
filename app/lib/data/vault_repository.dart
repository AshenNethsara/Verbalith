import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../domain/vault_word.dart';

class VaultRepository {
  static final VaultRepository instance = VaultRepository._();
  VaultRepository._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'verbalith_personal_vault_v2.db');
    _db = await openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vault_words (
            id TEXT PRIMARY KEY,
            word TEXT NOT NULL,
            pos TEXT NOT NULL,
            ipa TEXT,
            meaning TEXT NOT NULL,
            example TEXT,
            synonyms_json TEXT,
            antonyms_json TEXT,
            collocations_json TEXT,
            word_family_json TEXT,
            sinhala_hint TEXT,
            personal_note TEXT,
            tags_json TEXT,
            starred INTEGER DEFAULT 0,
            status TEXT DEFAULT 'new',
            reviews INTEGER DEFAULT 0,
            lapses INTEGER DEFAULT 0,
            stability REAL DEFAULT 0.0,
            difficulty REAL DEFAULT 5.0,
            interval_days INTEGER DEFAULT 0,
            due_at INTEGER DEFAULT 0,
            last_reviewed_at INTEGER DEFAULT 0,
            is_leech INTEGER DEFAULT 0,
            user_sentences_json TEXT,
            created_at INTEGER DEFAULT 0
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_vault_due ON vault_words(status, due_at)',
        );
        await db.execute('''
          CREATE TABLE daily_reviews (
            day_key TEXT PRIMARY KEY,
            count INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE review_logs (
            id TEXT PRIMARY KEY,
            word_id TEXT NOT NULL,
            rating INTEGER NOT NULL,
            mode TEXT NOT NULL,
            stability_after REAL NOT NULL,
            difficulty_after REAL NOT NULL,
            reviewed_at INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE vault_words ADD COLUMN last_reviewed_at INTEGER DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE vault_words ADD COLUMN is_leech INTEGER DEFAULT 0',
          );
          await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_vault_due ON vault_words(status, due_at)',
          );
          await db.execute('''
            CREATE TABLE IF NOT EXISTS review_logs (
              id TEXT PRIMARY KEY,
              word_id TEXT NOT NULL,
              rating INTEGER NOT NULL,
              mode TEXT NOT NULL,
              stability_after REAL NOT NULL,
              difficulty_after REAL NOT NULL,
              reviewed_at INTEGER NOT NULL
            )
          ''');
        }
      },
    );
    return _db!;
  }

  String _dayKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  Future<List<VaultWord>> getAllWords() async {
    final db = await database;
    final rows = await db.query('vault_words', orderBy: 'created_at DESC');
    return rows.map(VaultWord.fromDbMap).toList();
  }

  Future<void> upsertWord(VaultWord word) async {
    final db = await database;
    await db.insert(
      'vault_words',
      word.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteWord(String id) async {
    final db = await database;
    await db.delete('vault_words', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('vault_words');
  }

  Future<void> recordReview(
    VaultWord updatedWord, {
    ReviewRating rating = ReviewRating.good,
    PracticeMode mode = PracticeMode.flashcard,
  }) async {
    final db = await database;
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.insert(
        'vault_words',
        updatedWord.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'review_logs',
        {
          'id': 'log_${now.microsecondsSinceEpoch}',
          'word_id': updatedWord.id,
          'rating': rating.grade,
          'mode': mode.name,
          'stability_after': updatedWord.stability,
          'difficulty_after': updatedWord.difficulty,
          'reviewed_at': now.millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      final key = _dayKey(now);
      final existing = await txn.query(
        'daily_reviews',
        where: 'day_key = ?',
        whereArgs: [key],
      );
      final nextCount = existing.isEmpty
          ? 1
          : ((existing.first['count'] as num?)?.toInt() ?? 0) + 1;
      await txn.insert(
        'daily_reviews',
        {'day_key': key, 'count': nextCount},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<int> getTodayReviewCount() async {
    final db = await database;
    final key = _dayKey(DateTime.now());
    final rows = await db.query(
      'daily_reviews',
      where: 'day_key = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return 0;
    return (rows.first['count'] as num?)?.toInt() ?? 0;
  }

  Future<List<int>> get14DayHeatmap() async {
    final db = await database;
    final now = DateTime.now();
    final rows = await db.query('daily_reviews');
    final map = <String, int>{
      for (final r in rows)
        r['day_key'].toString(): (r['count'] as num?)?.toInt() ?? 0,
    };
    return List.generate(14, (i) {
      final dt = now.subtract(Duration(days: 13 - i));
      return map[_dayKey(dt)] ?? 0;
    });
  }

  String exportJsonString(List<VaultWord> words) {
    return const JsonEncoder.withIndent('  ')
        .convert(words.map((w) => w.toBackupJson()).toList());
  }

  String exportCsvString(List<VaultWord> words) {
    String esc(String v) => '"${v.replaceAll('"', '""')}"';
    final lines = <String>[
      'word,pos,ipa,meaning,example,synonyms,antonyms,collocations,family,sinhala,tags,status,leech',
      for (final w in words)
        [
          w.word,
          w.pos,
          w.ipa,
          w.meaning,
          w.example,
          w.synonyms.join('; '),
          w.antonyms.join('; '),
          w.collocations.join('; '),
          w.wordFamily.join('; '),
          w.sinhalaHint,
          w.tags.join('; '),
          w.status.key,
          w.isLeech ? 'yes' : 'no',
        ].map(esc).join(','),
    ];
    return lines.join('\n');
  }

  /// Idempotent JSON import: deduplicates by normalized word inside a single transaction.
  Future<int> importJsonString(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON array of words.');
    }
    final existing = await getAllWords();
    final byNormalized = <String, VaultWord>{
      for (final w in existing) w.normalizedWord: w,
    };

    final db = await database;
    int count = 0;
    await db.transaction((txn) async {
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final parsed = VaultWord.fromBackupJson(item);
          if (parsed.word.isEmpty || parsed.meaning.isEmpty) continue;
          final existingMatch = byNormalized[parsed.normalizedWord];
          final toSave = existingMatch != null
              ? parsed.copyWith(id: existingMatch.id)
              : parsed;
          await txn.insert(
            'vault_words',
            toSave.toDbMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          byNormalized[toSave.normalizedWord] = toSave;
          count++;
        }
      }
    });
    return count;
  }

  Future<void> seedStarterSamples() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final samples = <VaultWord>[
      VaultWord(
        id: 'sample_lucid',
        word: 'lucid',
        pos: 'Adjective',
        ipa: '/ˈluː.sɪd/',
        meaning: 'Expressed clearly; easy to understand and mentally sharp.',
        example: 'She gave a lucid explanation of how the system scales.',
        synonyms: const ['clear', 'articulate', 'coherent'],
        antonyms: const ['obscure', 'muddled'],
        collocations: const ['lucid explanation', 'lucid prose'],
        wordFamily: const ['lucidity (n)', 'lucidly (adv)'],
        sinhalaHint: 'පැහැදිලි / නිරවුල්',
        personalNote: 'Great upgrade for "very clear".',
        tags: const ['Work', 'Books'],
        starred: true,
        status: WordStatus.learning,
        reviews: 1,
        createdAt: now - 3000,
      ),
      VaultWord(
        id: 'sample_pragmatic',
        word: 'pragmatic',
        pos: 'Adjective',
        ipa: '/præɡˈmæt.ɪk/',
        meaning:
            'Dealing with things sensibly and realistically rather than theoretically.',
        example:
            'We took a pragmatic approach and shipped a working prototype first.',
        synonyms: const ['practical', 'realistic'],
        antonyms: const ['idealistic'],
        collocations: const ['pragmatic approach', 'pragmatic decision'],
        wordFamily: const ['pragmatism (n)', 'pragmatically (adv)'],
        sinhalaHint: 'ප්‍රායෝගිකව හිතන',
        tags: const ['Work'],
        starred: true,
        status: WordStatus.newWord,
        createdAt: now - 2000,
      ),
      VaultWord(
        id: 'sample_nuance',
        word: 'nuance',
        pos: 'Noun',
        ipa: '/ˈnjuː.ɑːns/',
        meaning: 'A subtle difference in meaning, expression, or tone.',
        example:
            'Good writing captures the subtle nuances of everyday emotion.',
        synonyms: const ['subtlety', 'distinction'],
        antonyms: const ['bluntness'],
        collocations: const ['subtle nuance', 'capture the nuance'],
        wordFamily: const ['nuanced (adj)'],
        sinhalaHint: 'සියුම් වෙනස',
        tags: const ['Books', 'Podcasts'],
        status: WordStatus.newWord,
        createdAt: now - 1000,
      ),
    ];
    for (final w in samples) {
      await upsertWord(w);
    }
  }
}
