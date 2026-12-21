import 'package:flutter_test/flutter_test.dart';
import 'package:verbalith/domain/vault_word.dart';

void main() {
  group('Verbalith Personal Vault SRS & Serialization', () {
    const sample = VaultWord(
      id: 'v1',
      word: 'lucid',
      pos: 'Adjective',
      ipa: '/ˈluː.sɪd/',
      meaning: 'Expressed clearly and easy to understand.',
      example: 'She gave a lucid explanation.',
      synonyms: ['clear', 'articulate'],
      antonyms: ['obscure'],
      collocations: ['lucid explanation'],
      wordFamily: ['lucidity (n)'],
      sinhalaHint: 'පැහැදිලි',
      personalNote: 'Book note',
      tags: ['Books', 'Work'],
    );

    test('VaultSrsEngine advances on Good and tracks lapses on Again', () {
      final afterGood = VaultSrsEngine.review(
        sample,
        ReviewRating.good,
        mode: PracticeMode.cloze,
      );
      expect(afterGood.reviews, 1);
      expect(afterGood.intervalDays, greaterThanOrEqualTo(1));
      expect(afterGood.status, WordStatus.learning);

      final afterAgain = VaultSrsEngine.review(
        afterGood,
        ReviewRating.again,
        mode: PracticeMode.reverse,
      );
      expect(afterAgain.lapses, 1);
      expect(afterAgain.intervalDays, 0);
      expect(afterAgain.status, WordStatus.learning);

      final afterMastered = VaultSrsEngine.review(
        afterAgain,
        ReviewRating.mastered,
        mode: PracticeMode.sentence,
      );
      expect(afterMastered.status, WordStatus.mastered);
      expect(afterMastered.intervalDays, greaterThanOrEqualTo(21));
    });

    test('VaultWord survives DB map and JSON backup round-trip', () {
      final fromDb = VaultWord.fromDbMap(sample.toDbMap());
      expect(fromDb.word, 'lucid');
      expect(fromDb.synonyms, ['clear', 'articulate']);
      expect(fromDb.tags, ['Books', 'Work']);

      final fromJson = VaultWord.fromBackupJson(sample.toBackupJson());
      expect(fromJson.ipa, '/ˈluː.sɪd/');
      expect(fromJson.collocations, ['lucid explanation']);
      expect(fromJson.sinhalaHint, 'පැහැදිලි');
    });
  });
}
