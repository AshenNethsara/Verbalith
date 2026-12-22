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

/// FSRS-5 4-grade review rating (1=Again, 2=Hard, 3=Good, 4=Easy).
enum ReviewRating {
  again(1, 'Again'),
  hard(2, 'Hard'),
  good(3, 'Good'),
  easy(4, 'Easy');

  final int grade;
  final String label;
  const ReviewRating(this.grade, this.label);
}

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
  final int lastReviewedAt;
  final bool isLeech;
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
    this.lastReviewedAt = 0,
    this.isLeech = false,
    this.userSentences = const [],
    this.createdAt = 0,
  });

  String get normalizedWord => word.trim().toLowerCase();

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
    int? lastReviewedAt,
    bool? isLeech,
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
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      isLeech: isLeech ?? this.isLeech,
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
      'last_reviewed_at': lastReviewedAt,
      'is_leech': isLeech ? 1 : 0,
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
      lastReviewedAt: (m['last_reviewed_at'] as num?)?.toInt() ?? 0,
      isLeech: (m['is_leech'] ?? 0) == 1 || m['is_leech'] == true,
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
      'lastReviewedAt': lastReviewedAt,
      'isLeech': isLeech,
      'userSentences': userSentences,
      'createdAt': createdAt,
    };
  }

  factory VaultWord.fromBackupJson(Map<String, dynamic> j) {
    List<String> asStrings(dynamic raw) {
      if (raw is List) {
        return raw
            .map((e) => e.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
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
      lastReviewedAt: (j['lastReviewedAt'] as num?)?.toInt() ?? 0,
      isLeech: j['isLeech'] == true,
      userSentences: asStrings(j['userSentences']),
      createdAt: (j['createdAt'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

/// Pure-Dart FSRS-5 (19-parameter) Spaced Repetition Engine with
/// Gentle Catch-Up backlog throttling and automatic Leech detection.
class Fsrs5Engine {
  static const List<double> w = [
    0.40255, // w0: initial stability Again
    1.18385, // w1: initial stability Hard
    3.173, // w2: initial stability Good
    15.69105, // w3: initial stability Easy
    7.1949, // w4: initial difficulty base
    0.5345, // w5: initial difficulty slope
    1.4604, // w6: difficulty delta
    0.0046, // w7: mean reversion weight
    1.54575, // w8: stability recall factor
    0.1192, // w9: stability power decay
    1.01925, // w10: retrievability gain
    1.9395, // w11: lapse stability base
    0.11, // w12: lapse difficulty power
    0.29605, // w13: lapse stability power
    2.2698, // w14: lapse retrievability gain
    0.2315, // w15: Hard penalty multiplier
    2.9898, // w16: Easy bonus multiplier
    0.51655, // w17: same-day stability exponent
    0.6621, // w18: same-day stability offset
  ];

  static const double _factor = 19.0 / 81.0;
  static const int defaultLeechThreshold = 4;
  static const int maxIntervalDays = 365;

  /// Power-law forgetting curve: R(t, S) = (1 + (19/81) * (t / S))^-0.5.
  /// Verified: when t == S, R(S, S) == 0.9.
  static double retrievability(double elapsedDays, double stability) {
    if (stability <= 0.0) return 0.0;
    if (elapsedDays <= 0.0) return 1.0;
    return math.pow(1.0 + _factor * (elapsedDays / stability), -0.5).toDouble();
  }

  /// Computes next review interval (days) for desired retention r in (0, 1).
  static int nextInterval(double stability, {double desiredRetention = 0.90}) {
    final r = desiredRetention.clamp(0.70, 0.97);
    final raw = (stability / _factor) * (math.pow(r, -2.0) - 1.0);
    return raw.round().clamp(1, maxIntervalDays);
  }

  static double _initialDifficulty(int grade) {
    return (w[4] - math.exp(w[5] * (grade - 1)) + 1.0).clamp(1.0, 10.0);
  }

  static double _nextDifficulty(double d, int grade) {
    final deltaD = -w[6] * (grade - 3);
    final damped = d + deltaD * ((10.0 - d) / 9.0);
    final targetD0 = _initialDifficulty(4);
    return (w[7] * targetD0 + (1.0 - w[7]) * damped).clamp(1.0, 10.0);
  }

  static double _stabilityAfterRecall(
    double d,
    double s,
    double r,
    int grade,
  ) {
    final hardPenalty = grade == 2 ? w[15] : 1.0;
    final easyBonus = grade == 4 ? w[16] : 1.0;
    final inc = math.exp(w[8]) *
        (11.0 - d) *
        math.pow(s, -w[9]) *
        (math.exp(w[10] * (1.0 - r)) - 1.0) *
        hardPenalty *
        easyBonus;
    return (s * (inc + 1.0)).clamp(0.1, 3650.0);
  }

  static double _stabilityAfterLapse(double d, double s, double r) {
    final nextS = w[11] *
        math.pow(d, -w[12]) *
        (math.pow(s + 1.0, w[13]) - 1.0) *
        math.exp(w[14] * (1.0 - r));
    return math.min(s, nextS).clamp(0.1, 3650.0);
  }

  static double _sameDayStability(double s, int grade) {
    return (s * math.exp(w[17] * (grade - 3 + w[18]))).clamp(0.1, 3650.0);
  }

  /// Reviews a VaultWord using exact FSRS-5 equations and returns the updated state.
  static VaultWord review(
    VaultWord card,
    ReviewRating rating, {
    required PracticeMode mode,
    DateTime? now,
    double desiredRetention = 0.90,
    int leechThreshold = defaultLeechThreshold,
  }) {
    final ts = now ?? DateTime.now();
    final nowMs = ts.millisecondsSinceEpoch;
    final g = rating.grade;
    final isFirstReview = card.reviews == 0 || card.stability <= 0.0;

    double nextD;
    double nextS;
    int lapses = card.lapses;

    if (isFirstReview) {
      nextS = w[g - 1];
      nextD = _initialDifficulty(g);
      if (rating == ReviewRating.again) {
        lapses += 1;
      }
    } else {
      final elapsedDays = card.lastReviewedAt > 0
          ? math.max(0.0, (nowMs - card.lastReviewedAt) / 86400000.0)
          : math.max(0.0, card.intervalDays.toDouble());

      nextD = _nextDifficulty(card.difficulty, g);

      if (elapsedDays < 1.0) {
        // FSRS-5 explicit same-day stability formula
        nextS = _sameDayStability(card.stability, g);
        if (rating == ReviewRating.again) {
          lapses += 1;
        }
      } else {
        final r = retrievability(elapsedDays, card.stability);
        if (rating == ReviewRating.again) {
          lapses += 1;
          nextS = _stabilityAfterLapse(nextD, card.stability, r);
        } else {
          nextS = _stabilityAfterRecall(nextD, card.stability, r, g);
        }
      }
    }

    // Active production modes (Cloze, Reverse, Sentence) reinforce memory slightly
    if (rating != ReviewRating.again &&
        (mode == PracticeMode.cloze ||
            mode == PracticeMode.reverse ||
            mode == PracticeMode.sentence)) {
      nextS = (nextS * 1.05).clamp(0.1, 3650.0);
    }

    final int intervalDays = rating == ReviewRating.again
        ? 0
        : nextInterval(nextS, desiredRetention: desiredRetention);

    final int dueAt = rating == ReviewRating.again
        ? ts.add(const Duration(minutes: 10)).millisecondsSinceEpoch
        : ts.add(Duration(days: intervalDays)).millisecondsSinceEpoch;

    final WordStatus nextStatus = rating == ReviewRating.again
        ? WordStatus.learning
        : (intervalDays >= 21 ? WordStatus.mastered : WordStatus.learning);

    final bool isLeech = card.isLeech || lapses >= leechThreshold;

    return card.copyWith(
      status: nextStatus,
      reviews: card.reviews + 1,
      lapses: lapses,
      stability: nextS,
      difficulty: nextD,
      intervalDays: intervalDays,
      dueAt: dueAt,
      lastReviewedAt: nowMs,
      isLeech: isLeech,
    );
  }

  /// Human-readable preview label for each FSRS-5 rating button (e.g. "10m", "3d").
  static String previewIntervalLabel(
    VaultWord card,
    ReviewRating rating, {
    required PracticeMode mode,
    DateTime? now,
    double desiredRetention = 0.90,
  }) {
    if (rating == ReviewRating.again) return '10m';
    final simulated = review(
      card,
      rating,
      mode: mode,
      now: now,
      desiredRetention: desiredRetention,
    );
    final d = simulated.intervalDays;
    if (d < 30) return '${d}d';
    final months = (d / 30.0).round();
    return '${months}mo';
  }

  /// Gentle Catch-Up Queue: prioritizes due cards by ascending Retrievability R(t,S)
  /// (closest to forgetting first) and caps session size to prevent review avalanche guilt.
  static List<VaultWord> buildGentleQueue(
    List<VaultWord> words, {
    required String scope,
    int sessionCap = 20,
    DateTime? now,
  }) {
    final ts = (now ?? DateTime.now()).millisecondsSinceEpoch;
    List<VaultWord> pool = List.of(words);

    if (scope == 'due') {
      final due = pool
          .where((w) =>
              w.status == WordStatus.newWord ||
              w.dueAt == 0 ||
              w.dueAt <= ts)
          .toList();
      pool = due.isNotEmpty
          ? due
          : pool.where((w) => w.status != WordStatus.mastered).toList();
      if (pool.isEmpty) pool = List.of(words);
    } else if (scope == 'weak') {
      pool = pool
          .where((w) =>
              w.isLeech || w.lapses > 0 || w.status == WordStatus.learning)
          .toList();
    } else if (scope == 'starred') {
      pool = pool.where((w) => w.starred).toList();
    }

    // Sort by ascending retrievability (most at-risk review cards first, then new words)
    double score(VaultWord w) {
      if (w.reviews == 0 || w.stability <= 0) return 0.95;
      final elapsed = w.lastReviewedAt > 0
          ? math.max(0.0, (ts - w.lastReviewedAt) / 86400000.0)
          : 1.0;
      return retrievability(elapsed, w.stability);
    }

    pool.sort((a, b) => score(a).compareTo(score(b)));
    if (scope == 'due' && sessionCap > 0 && pool.length > sessionCap) {
      return pool.sublist(0, sessionCap);
    }
    return pool;
  }
}

/// Backward-compatible alias for Fsrs5Engine.
typedef VaultSrsEngine = Fsrs5Engine;
