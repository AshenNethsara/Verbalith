import 'dart:convert';
import 'package:http/http.dart' as http;

class AutoFillResult {
  final String ipa;
  final String pos;
  final String meaning;
  final String example;
  final List<String> synonyms;
  final List<String> antonyms;

  const AutoFillResult({
    this.ipa = '',
    this.pos = 'Verb',
    this.meaning = '',
    this.example = '',
    this.synonyms = const [],
    this.antonyms = const [],
  });
}

class DictionaryAutoFillService {
  static Future<AutoFillResult?> lookup(String word) async {
    final cleaned = word.trim();
    if (cleaned.isEmpty) return null;

    try {
      final uri = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(cleaned)}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 7));
      if (res.statusCode != 200) return null;

      final decoded = jsonDecode(res.body);
      if (decoded is! List || decoded.isEmpty) return null;
      final entry = decoded.first as Map<String, dynamic>;

      String ipa = (entry['phonetic'] ?? '').toString();
      if (ipa.isEmpty && entry['phonetics'] is List) {
        for (final p in (entry['phonetics'] as List)) {
          if (p is Map && (p['text'] ?? '').toString().isNotEmpty) {
            ipa = p['text'].toString();
            break;
          }
        }
      }

      String pos = 'Verb';
      String meaning = '';
      String example = '';
      final synonyms = <String>[];
      final antonyms = <String>[];

      if (entry['meanings'] is List && (entry['meanings'] as List).isNotEmpty) {
        final m = (entry['meanings'] as List).first as Map<String, dynamic>;
        final rawPos = (m['partOfSpeech'] ?? '').toString().toLowerCase();
        pos = switch (rawPos) {
          'noun' => 'Noun',
          'adjective' => 'Adjective',
          'adverb' => 'Adverb',
          _ => 'Verb',
        };

        if (m['definitions'] is List && (m['definitions'] as List).isNotEmpty) {
          final d = (m['definitions'] as List).first as Map<String, dynamic>;
          meaning = (d['definition'] ?? '').toString();
          example = (d['example'] ?? '').toString();
        }
        if (m['synonyms'] is List) {
          synonyms.addAll((m['synonyms'] as List).take(5).map((e) => e.toString()));
        }
        if (m['antonyms'] is List) {
          antonyms.addAll((m['antonyms'] as List).take(4).map((e) => e.toString()));
        }
      }

      return AutoFillResult(
        ipa: ipa,
        pos: pos,
        meaning: meaning,
        example: example,
        synonyms: synonyms,
        antonyms: antonyms,
      );
    } catch (_) {
      return null;
    }
  }
}
