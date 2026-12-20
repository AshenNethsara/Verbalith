import 'dart:convert';

enum DrillType { flashcard, mcq, cloze, scenario, dictation }

enum CardLifecycle {
  newCard('NEW'),
  learning('LEARNING'),
  reviewing('REVIEWING'),
  mastered('MASTERED'),
  knownSkipped('KNOWN_SKIPPED');

  final String dbValue;
  const CardLifecycle(this.dbValue);

  static CardLifecycle fromDb(String raw) {
    return CardLifecycle.values.firstWhere(
      (e) => e.dbValue == raw,
      orElse: () => CardLifecycle.newCard,
    );
  }
}

class VocabSense {
  final String definition;
  final String? example1;
  final String? example2;
  final String? clozeSentence;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> collocations;

  const VocabSense({
    required this.definition,
    this.example1,
    this.example2,
    this.clozeSentence,
    this.synonyms = const [],
    this.antonyms = const [],
    this.collocations = const [],
  });

  factory VocabSense.fromMap(Map<String, Object?> map) {
    List<String> decodeList(Object? raw) {
      if (raw == null || raw.toString().isEmpty) return const [];
      final decoded = jsonDecode(raw.toString());
      return decoded is List ? decoded.map((e) => e.toString()).toList() : const [];
    }

    return VocabSense(
      definition: (map['definition'] ?? '').toString(),
      example1: map['example_1']?.toString(),
      example2: map['example_2']?.toString(),
      clozeSentence: map['cloze_sentence']?.toString(),
      synonyms: decodeList(map['synonyms_json']),
      antonyms: decodeList(map['antonyms_json']),
      collocations: decodeList(map['collocations_json']),
    );
  }
}

class VocabEntry {
  final String id;
  final String headword;
  final String? lemmaId;
  final String entryType;
  final String? pos;
  final String? ipaUs;
  final String? ipaUk;
  final String? cefr;
  final String? registerTag;
  final String regionTag;
  final bool ieltsWorkSafe;
  final bool isMature;
  final String? sinhalaHint;
  final String? usageNote;
  final String packId;
  final String sourceLicense;
  final List<VocabSense> senses;

  const VocabEntry({
    required this.id,
    required this.headword,
    this.lemmaId,
    required this.entryType,
    this.pos,
    this.ipaUs,
    this.ipaUk,
    this.cefr,
    this.registerTag,
    this.regionTag = 'global',
    this.ieltsWorkSafe = true,
    this.isMature = false,
    this.sinhalaHint,
    this.usageNote,
    required this.packId,
    required this.sourceLicense,
    this.senses = const [],
  });

  VocabSense? get primarySense => senses.isNotEmpty ? senses.first : null;

  factory VocabEntry.fromMap(Map<String, Object?> map, List<VocabSense> senses) {
    return VocabEntry(
      id: map['id'].toString(),
      headword: map['headword'].toString(),
      lemmaId: map['lemma_id']?.toString(),
      entryType: map['entry_type'].toString(),
      pos: map['pos']?.toString(),
      ipaUs: map['ipa_us']?.toString(),
      ipaUk: map['ipa_uk']?.toString(),
      cefr: map['cefr']?.toString(),
      registerTag: map['register_tag']?.toString(),
      regionTag: (map['region_tag'] ?? 'global').toString(),
      ieltsWorkSafe: (map['ielts_work_safe'] as int? ?? 1) == 1,
      isMature: (map['is_mature'] as int? ?? 0) == 1,
      sinhalaHint: map['sinhala_hint']?.toString(),
      usageNote: map['usage_note']?.toString(),
      packId: map['pack_id'].toString(),
      sourceLicense: map['source_license'].toString(),
      senses: senses,
    );
  }
}

class UserCard {
  final String id;
  final String? entryId;
  final String? customHeadword;
  final String enrichmentStatus;
  final CardLifecycle state;
  final int stage; // 1 = Recognition, 2 = Active Recall
  final bool activeRecallPassed;
  final double stability;
  final double difficulty;
  final double easeFactor;
  final int intervalDays;
  final int reps;
  final int lapses;
  final int? dueAt;
  final String? simpleNote;
  final String? personalExample;
  final String? mnemonic;
  final String? sourceContext;

  const UserCard({
    required this.id,
    this.entryId,
    this.customHeadword,
    this.enrichmentStatus = 'COMPLETE',
    this.state = CardLifecycle.newCard,
    this.stage = 1,
    this.activeRecallPassed = false,
    this.stability = 0.0,
    this.difficulty = 5.0,
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    this.reps = 0,
    this.lapses = 0,
    this.dueAt,
    this.simpleNote,
    this.personalExample,
    this.mnemonic,
    this.sourceContext,
  });

  UserCard copyWith({
    CardLifecycle? state,
    int? stage,
    bool? activeRecallPassed,
    double? stability,
    double? difficulty,
    double? easeFactor,
    int? intervalDays,
    int? reps,
    int? lapses,
    int? dueAt,
    String? simpleNote,
    String? personalExample,
    String? mnemonic,
    String? sourceContext,
  }) {
    return UserCard(
      id: id,
      entryId: entryId,
      customHeadword: customHeadword,
      enrichmentStatus: enrichmentStatus,
      state: state ?? this.state,
      stage: stage ?? this.stage,
      activeRecallPassed: activeRecallPassed ?? this.activeRecallPassed,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      dueAt: dueAt ?? this.dueAt,
      simpleNote: simpleNote ?? this.simpleNote,
      personalExample: personalExample ?? this.personalExample,
      mnemonic: mnemonic ?? this.mnemonic,
      sourceContext: sourceContext ?? this.sourceContext,
    );
  }
}
