import 'dart:convert';
import 'dart:math' as math;

enum WordStatus {
  newWord('new', 'New'),
  learning('learning', 'Learning'),
  mastered('mastered', 'Mastered');

  final String key;
  final String label;
  const WordStatus(this.key, this.label);

  static WordStatus fromKey(String? raw) {
    return WordStatus.values.firstWhere(
      (s) => s.key == raw,
      orElse: () => WordStatus.newWord,
    );
  }
}

enum PracticeMode {
  flashcard('Flashcard'),
  cloze('Cloze'),
  reverse('Reverse'),
  listen('Listen'),
  sentence('Sentence');

  final String label;
  const PracticeMode(this.label);
}

enum ReviewRating { again, good, mastered }

class VaultWord {
  final String id;
  final String word;
  final String pos;
  final String ipa;
  final String meaning;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> collocations;
  final List<String> wordFamily;
  final String sinhalaHint;
  final String personalNote;
  final List<String> tags;
  final bool starred;
  final WordStatus status;
  final int reviews;
  final int lapses;
  final double stability;
  final double difficulty;
  final int intervalDays;
  final int dueAt;
  final List<String> userSentences;
  final int createdAt;

  const VaultWord({
    required this.id,
    required this.word,
    this.pos = 'Verb',
    this.ipa = '',
    required this.meaning,
    this.example = '',
    this.synonyms = const [],
    this.antonyms = const [],
    this.collocations = const [],
    this.wordFamily = const [],
    this.sinhalaHint = '',
    this.personalNote = '',
    this.tags = const [],
    this.starred = false,
    this.status = WordStatus.newWord,
    this.reviews = 0,
    this.lapses = 0,
    this.stability = 0.0,
    this.difficulty = 5.0,
    this.intervalDays = 0,
    this.dueAt = 0,
    this.userSentences = const [],
    this.createdAt = 0,
  });

  bool get hasDeepDetails =>
      synonyms.isNotEmpty ||
      antonyms.isNotEmpty ||
      collocations.isNotEmpty ||
      wordFamily.isNotEmpty ||
      personalNote.isNotEmpty ||
      userSentences.isNotEmpty;

  VaultWord copyWith({
    String? id,
    String? word,
    String? pos,
    String? ipa,
    String? meaning,
    String? example,
    List<String>? synonyms,
    List<String>? antonyms,
    List<String>? collocations,
    List<String>? wordFamily,
    String? sinhalaHint,
    String? personalNote,
    List<String>? tags,
    bool? starred,
    WordStatus? status,
    int? reviews,
    int? lapses,
    double? stability,
    double? difficulty,
    int? intervalDays,
    int? dueAt,
    List<String>? userSentences,
    int? createdAt,
  }) {
    return VaultWord(
      id: id ?? this.id,
      word: word ?? this.word,
      pos: pos ?? this.pos,
      ipa: ipa ?? this.ipa,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      synonyms: synonyms ?? this.synonyms,
      antonyms: antonyms ?? this.antonyms,
      collocations: collocations ?? this.collocations,
      wordFamily: wordFamily ?? this.wordFamily,
      sinhalaHint: sinhalaHint ?? this.sinhalaHint,
      personalNote: personalNote ?? this.personalNote,
      tags: tags ?? this.tags,
      starred: starred ?? this.starred,
      status: status ?? this.status,
      reviews: reviews ?? this.reviews,
      lapses: lapses ?? this.lapses,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      intervalDays: intervalDays ?? this.intervalDays,
      dueAt: dueAt ?? this.dueAt,
      userSentences: userSentences ?? this.userSentences,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'word': word,
      'pos': pos,
      'ipa': ipa,
      'meaning': meaning,
      'example': example,
      'synonyms_json': jsonEncode(synonyms),
      'antonyms_json': jsonEncode(antonyms),
      'collocations_json': jsonEncode(collocations),
      'word_family_json': jsonEncode(wordFamily),
      'sinhala_hint': sinhalaHint,
      'personal_note': personalNote,
      'tags_json': jsonEncode(tags),
      'starred': starred ? 1 : 0,
      'status': status.key,
      'reviews': reviews,
      'lapses': lapses,
      'stability': stability,
      'difficulty': difficulty,
      'interval_days': intervalDays,
      'due_at': dueAt,
      'user_sentences_json': jsonEncode(userSentences),
      'created_at': createdAt,
    };
  }

  factory VaultWord.fromDbMap(Map<String, dynamic> m) {
    List<String> decodeList(dynamic raw) {
      if (raw == null) return const [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      try {
        final decoded = jsonDecode(raw.toString());
        if (decoded is List) return decoded.map((e) => e.toString()).toList();
      } catch (_) {}
      return const [];
    }

    return VaultWord(
      id: (m['id'] ?? '').toString(),
      word: (m['word'] ?? '').toString(),
      pos: (m['pos'] ?? 'Verb').toString(),
      ipa: (m['ipa'] ?? '').toString(),
      meaning: (m['meaning'] ?? '').toString(),
      example: (m['example'] ?? '').toString(),
      synonyms: decodeList(m['synonyms_json']),
      antonyms: decodeList(m['antonyms_json']),
      collocations: decodeList(m['collocations_json']),
      wordFamily: decodeList(m['word_family_json']),
      sinhalaHint: (m['sinhala_hint'] ?? '').toString(),
      personalNote: (m['personal_note'] ?? '').toString(),
      tags: decodeList(m['tags_json']),
      starred: (m['starred'] ?? 0) == 1 || m['starred'] == true,
      status: WordStatus.fromKey(m['status']?.toString()),
      reviews: (m['reviews'] as num?)?.toInt() ?? 0,
      lapses: (m['lapses'] as num?)?.toInt() ?? 0,
      stability: (m['stability'] as num?)?.toDouble() ?? 0.0,
      difficulty: (m['difficulty'] as num?)?.toDouble() ?? 5.0,
      intervalDays: (m['interval_days'] as num?)?.toInt() ?? 0,
      dueAt: (m['due_at'] as num?)?.toInt() ?? 0,
      userSentences: decodeList(m['user_sentences_json']),
      createdAt: (m['created_at'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toBackupJson() {
    return {
      'id': id,
      'word': word,
      'pos': pos,
      'ipa': ipa,
      'meaning': meaning,
      'example': example,
      'synonyms': synonyms,
      'antonyms': antonyms,
      'collocations': collocations,
      'family': wordFamily,
      'sinhala': sinhalaHint,
      'note': personalNote,
      'tags': tags,
      'starred': starred,
      'status': status.key,
      'reviews': reviews,
      'lapses': lapses,
      'stability': stability,
      'difficulty': difficulty,
      'intervalDays': intervalDays,
      'dueAt': dueAt,
      'userSentences': userSentences,
      'createdAt': createdAt,
    };
  }

  factory VaultWord.fromBackupJson(Map<String, dynamic> j) {
    List<String> asStrings(dynamic raw) {
      if (raw is List) return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      return const [];
    }

    return VaultWord(
      id: (j['id'] ?? 'v_${DateTime.now().microsecondsSinceEpoch}').toString(),
      word: (j['word'] ?? '').toString().trim(),
      pos: (j['pos'] ?? 'Verb').toString(),
      ipa: (j['ipa'] ?? '').toString(),
      meaning: (j['meaning'] ?? '').toString(),
      example: (j['example'] ?? '').toString(),
      synonyms: asStrings(j['synonyms']),
      antonyms: asStrings(j['antonyms']),
      collocations: asStrings(j['collocations']),
      wordFamily: asStrings(j['family'] ?? j['wordFamily']),
      sinhalaHint: (j['sinhala'] ?? j['sinhalaHint'] ?? '').toString(),
      personalNote: (j['note'] ?? j['personalNote'] ?? '').toString(),
      tags: asStrings(j['tags']),
      starred: j['starred'] == true,
      status: WordStatus.fromKey(j['status']?.toString()),
      reviews: (j['reviews'] as num?)?.toInt() ?? 0,
      lapses: (j['lapses'] as num?)?.toInt() ?? 0,
      stability: (j['stability'] as num?)?.toDouble() ?? 0.0,
      difficulty: (j['difficulty'] as num?)?.toDouble() ?? 5.0,
      intervalDays: (j['intervalDays'] as num?)?.toInt() ?? 0,
      dueAt: (j['dueAt'] as num?)?.toInt() ?? 0,
      userSentences: asStrings(j['userSentences']),
      createdAt: (j['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class VaultSrsEngine {
  /// Deterministic FSRS-inspired scheduler for Personal Vocabulary Vault.
  static VaultWord review(
    VaultWord card,
    ReviewRating rating, {
    required PracticeMode mode,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();
    double difficulty = card.difficulty;
    double stability = card.stability;
    int lapses = card.lapses;
    final int reviews = card.reviews + 1;
    int intervalDays;
    WordStatus nextStatus;

    if (rating == ReviewRating.again) {
      lapses += 1;
      difficulty = math.min(10.0, difficulty + 0.8);
      stability = math.max(0.5, stability * 0.4);
      intervalDays = 0;
      nextStatus = WordStatus.learning;
    } else if (rating == ReviewRating.mastered) {
      difficulty = math.max(1.0, difficulty - 0.5);
      stability = math.max(21.0, stability * 3.0);
      intervalDays = math.max(21, stability.round());
      nextStatus = WordStatus.mastered;
    } else {
      final baseS = stability <= 0 ? 1.5 : stability;
      final modeBonus = (mode == PracticeMode.cloze ||
              mode == PracticeMode.reverse ||
              mode == PracticeMode.sentence)
          ? 2.6
          : 2.2;
      final diffFactor = math.max(0.65, 1.35 - (difficulty * 0.06));
      stability = math.min(3650.0, baseS * modeBonus * diffFactor);
      difficulty = math.max(1.0, difficulty - 0.15);
      intervalDays = math.max(1, stability.round());
      nextStatus = (intervalDays >= 21 || reviews >= 4)
          ? WordStatus.mastered
          : WordStatus.learning;
    }

    final dueAt = intervalDays == 0
        ? ts.add(const Duration(minutes: 10)).millisecondsSinceEpoch
        : ts.add(Duration(days: intervalDays)).millisecondsSinceEpoch;

    return card.copyWith(
      status: nextStatus,
      reviews: reviews,
      lapses: lapses,
      stability: stability,
      difficulty: difficulty,
      intervalDays: intervalDays,
      dueAt: dueAt,
    );
  }
}
