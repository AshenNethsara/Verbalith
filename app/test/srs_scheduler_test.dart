import 'package:flutter_test/flutter_test.dart';
import 'package:verbalith/domain/models.dart';
import 'package:verbalith/domain/srs_scheduler.dart';

void main() {
  group('Dual SRS Schedulers (FSRS & SM-2)', () {
    const baseCard = UserCard(id: 'c1', entryId: 'w_mitigate_v');

    test('FSRS advances Stage 1 -> Stage 2 on Good rating and increases stability', () {
      final fsrs = FsrsScheduler();
      final after1 = fsrs.schedule(baseCard, ReviewRating.good, drillType: DrillType.flashcard);
      expect(after1.stage, 2);
      expect(after1.intervalDays, greaterThanOrEqualTo(1));
      expect(after1.state, CardLifecycle.learning);

      final after2 = fsrs.schedule(after1, ReviewRating.easy, drillType: DrillType.cloze);
      expect(after2.activeRecallPassed, isTrue);
      expect(after2.intervalDays, greaterThan(after1.intervalDays));
    });

    test('FSRS reaches MASTERED only when interval >= 21d AND active recall passed', () {
      final fsrs = FsrsScheduler();
      var card = baseCard.copyWith(stability: 12.0, stage: 2, activeRecallPassed: false);
      final passiveReview = fsrs.schedule(card, ReviewRating.good, drillType: DrillType.flashcard);
      expect(passiveReview.intervalDays, greaterThanOrEqualTo(21));
      expect(passiveReview.state, CardLifecycle.reviewing);

      final activeReview = fsrs.schedule(card, ReviewRating.good, drillType: DrillType.cloze);
      expect(activeReview.activeRecallPassed, isTrue);
      expect(activeReview.state, CardLifecycle.mastered);
    });

    test('SM-2 follows classic 1d -> 6d -> EF*interval progression and resets on Again', () {
      final sm2 = Sm2Scheduler();
      final r1 = sm2.schedule(baseCard, ReviewRating.good, drillType: DrillType.mcq);
      expect(r1.intervalDays, 1);

      final r2 = sm2.schedule(r1, ReviewRating.good, drillType: DrillType.cloze);
      expect(r2.intervalDays, 6);

      final lapse = sm2.schedule(r2, ReviewRating.again, drillType: DrillType.cloze);
      expect(lapse.intervalDays, 0);
      expect(lapse.reps, 0);
      expect(lapse.lapses, 1);
      expect(lapse.state, CardLifecycle.learning);
    });
  });
}
