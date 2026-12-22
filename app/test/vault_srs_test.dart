import 'package:flutter_test/flutter_test.dart';
import 'package:verbalith/domain/vault_word.dart';

void main() {
  group('Fsrs5Engine mathematical verification', () {
    test('retrievability R(S, S) equals exactly 0.90', () {
      expect(Fsrs5Engine.retrievability(10.0, 10.0), closeTo(0.90, 1e-9));
      expect(Fsrs5Engine.retrievability(0.0, 10.0), equals(1.0));
      expect(Fsrs5Engine.retrievability(5.0, 0.0), equals(0.0));
    });

    test('initial review intervals follow monotonicity Again < Hard <= Good < Easy',
        () {
      const card = VaultWord(
        id: 'w1',
        word: 'lucid',
        meaning: 'Expressed clearly',
      );
      final now = DateTime(2026, 12, 22, 10, 0);

      final again = Fsrs5Engine.review(
        card,
        ReviewRating.again,
        mode: PracticeMode.flashcard,
        now: now,
      );
      final hard = Fsrs5Engine.review(
        card,
        ReviewRating.hard,
        mode: PracticeMode.flashcard,
        now: now,
      );
      final good = Fsrs5Engine.review(
        card,
        ReviewRating.good,
        mode: PracticeMode.flashcard,
        now: now,
      );
      final easy = Fsrs5Engine.review(
        card,
        ReviewRating.easy,
        mode: PracticeMode.flashcard,
        now: now,
      );

      expect(again.intervalDays, equals(0));
      expect(again.lapses, equals(1));
      expect(hard.intervalDays, greaterThanOrEqualTo(1));
      expect(good.intervalDays, greaterThanOrEqualTo(hard.intervalDays));
      expect(easy.intervalDays, greaterThan(good.intervalDays));
    });

    test('lapse reduces stability and triggers automatic leech flag at threshold',
        () {
      var card = const VaultWord(
        id: 'w2',
        word: 'ephemeral',
        meaning: 'Lasting for a very short time',
      );
      var t = DateTime(2026, 12, 1, 9, 0);

      card = Fsrs5Engine.review(
        card,
        ReviewRating.good,
        mode: PracticeMode.flashcard,
        now: t,
      );
      final initialS = card.stability;

      for (int i = 0; i < Fsrs5Engine.defaultLeechThreshold; i++) {
        t = t.add(const Duration(days: 2));
        card = Fsrs5Engine.review(
          card,
          ReviewRating.again,
          mode: PracticeMode.flashcard,
          now: t,
        );
      }

      expect(card.lapses, equals(Fsrs5Engine.defaultLeechThreshold));
      expect(card.isLeech, isTrue);
      expect(card.stability, lessThanOrEqualTo(initialS));
    });

    test('Gentle Catch-Up caps overdue backlog and sorts by ascending retrievability',
        () {
      final now = DateTime(2026, 12, 22, 10, 0);
      final words = List.generate(30, (i) {
        return VaultWord(
          id: 'w_$i',
          word: 'word$i',
          meaning: 'meaning $i',
          status: WordStatus.learning,
          reviews: 2,
          stability: (i + 1).toDouble(),
          lastReviewedAt:
              now.subtract(const Duration(days: 10)).millisecondsSinceEpoch,
          dueAt: now.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        );
      });

      final queue = Fsrs5Engine.buildGentleQueue(
        words,
        scope: 'due',
        sessionCap: 15,
        now: now,
      );

      expect(queue.length, equals(15));
      // Lowest stability (word0, stability=1.0) has lowest retrievability -> first!
      expect(queue.first.id, equals('w_0'));
    });

    test('VaultWord backup JSON round-trip preserves FSRS-5 & leech fields', () {
      const original = VaultWord(
        id: 'w_rt',
        word: 'pragmatic',
        pos: 'Adjective',
        ipa: '/præɡˈmæt.ɪk/',
        meaning: 'Sensible and realistic',
        tags: ['Work'],
        starred: true,
        status: WordStatus.learning,
        reviews: 4,
        lapses: 4,
        stability: 6.25,
        difficulty: 6.1,
        intervalDays: 6,
        lastReviewedAt: 1766390000000,
        isLeech: true,
      );

      final restored = VaultWord.fromBackupJson(original.toBackupJson());
      expect(restored.word, equals('pragmatic'));
      expect(restored.stability, closeTo(6.25, 1e-9));
      expect(restored.lastReviewedAt, equals(1766390000000));
      expect(restored.isLeech, isTrue);
      expect(restored.normalizedWord, equals('pragmatic'));
    });
  });
}
