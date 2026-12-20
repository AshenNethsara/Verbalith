import 'dart:convert';
import 'package:http/http.dart' as http;

class OnlineLookupResult {
  final String headword;
  final String? ipa;
  final String? pos;
  final String definition;
  final String? example;

  const OnlineLookupResult({
    required this.headword,
    this.ipa,
    this.pos,
    required this.definition,
    this.example,
  });
}

/// Keyless open-dictionary fallback when a rare word is absent from local SQLite.
class DictionaryFallbackService {
  static Future<OnlineLookupResult?> lookup(String word) async {
    final clean = word.trim().toLowerCase();
    if (clean.isEmpty) return null;

    try {
      final uri = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(clean)}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode != 200) return null;

      final list = jsonDecode(resp.body);
      if (list is! List || list.isEmpty) return null;

      final first = list.first as Map<String, dynamic>;
      final phonetic = first['phonetic']?.toString();
      final meanings = (first['meanings'] as List?) ?? const [];
      if (meanings.isEmpty) return null;

      final m0 = meanings.first as Map<String, dynamic>;
      final pos = m0['partOfSpeech']?.toString();
      final defs = (m0['definitions'] as List?) ?? const [];
      if (defs.isEmpty) return null;

      final d0 = defs.first as Map<String, dynamic>;
      return OnlineLookupResult(
        headword: first['word']?.toString() ?? clean,
        ipa: phonetic,
        pos: pos,
        definition: d0['definition']?.toString() ?? '',
        example: d0['example']?.toString(),
      );
    } catch (_) {
      // Offline or rate-limited: caller queues card with enrichment_status = PENDING
      return null;
    }
  }
}
