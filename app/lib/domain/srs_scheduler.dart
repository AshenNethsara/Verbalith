import 'dart:math' as math;
import 'models.dart';

/// Unified rating scale shared by FSRS and SM-2.
enum ReviewRating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  final int value;
  const ReviewRating(this.value);
}

abstract class SrsScheduler {
  String get id;

  UserCard schedule(
    UserCard card,
    ReviewRating rating, {
    required DrillType drillType,
    DateTime? now,
  });

  String previewIntervalLabel(UserCard card, ReviewRating rating) {
    final next = schedule(card, rating, drillType: DrillType.flashcard);
    if (next.intervalDays <= 0) return '10m';
    return '${next.intervalDays}d';
  }
}

/// Modern deterministic FSRS-inspired scheduler (default).
class FsrsScheduler extends SrsScheduler {
  @override
  String get id => 'fsrs';

  @override
  UserCard schedule(
    UserCard card,
    ReviewRating rating, {
    required DrillType drillType,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();
    final isActiveDrill = drillType == DrillType.cloze ||
        drillType == DrillType.scenario ||
        drillType == DrillType.dictation;

    double difficulty = card.difficulty;
    double stability = card.stability;
    int lapses = card.lapses;
    int reps = card.reps + 1;
    int intervalDays;

    if (rating == ReviewRating.again) {
      lapses += 1;
      difficulty = math.min(10.0, difficulty + 0.8);
      stability = math.max(0.5, stability * 0.4);
      intervalDays = 0; // Re-queue in 10 minutes
    } else {
      final baseS = stability <= 0 ? 1.2 : stability;
      final mult = switch (rating) {
        ReviewRating.hard => 1.35,
        ReviewRating.good => 2.45,
        ReviewRating.easy => 3.6,
        ReviewRating.again => 0.4,
      };
      final diffFactor = math.max(0.65, 1.35 - (difficulty * 0.06));
      stability = math.min(3650.0, baseS * mult * diffFactor);
      difficulty = switch (rating) {
        ReviewRating.hard => math.min(10.0, difficulty + 0.35),
        ReviewRating.good => math.max(1.0, difficulty - 0.1),
        ReviewRating.easy => math.max(1.0, difficulty - 0.45),
        ReviewRating.again => difficulty,
      };
      intervalDays = math.max(1, stability.round());
    }

    final passedActive = card.activeRecallPassed ||
        (isActiveDrill && rating.value >= ReviewRating.good.value);
    final nextStage = (card.stage == 1 && rating.value >= ReviewRating.good.value)
        ? 2
        : card.stage;

    final nextState = _computeLifecycle(
      intervalDays: intervalDays,
      rating: rating,
      passedActive: passedActive,
    );

    final dueAt = intervalDays == 0
        ? ts.add(const Duration(minutes: 10)).millisecondsSinceEpoch
        : ts.add(Duration(days: intervalDays)).millisecondsSinceEpoch;

    return card.copyWith(
      state: nextState,
      stage: nextStage,
      activeRecallPassed: passedActive,
      stability: stability,
      difficulty: difficulty,
      intervalDays: intervalDays,
      reps: reps,
      lapses: lapses,
      dueAt: dueAt,
    );
  }
}

/// Classic SM-2 scheduler (user-selectable in Settings).
class Sm2Scheduler extends SrsScheduler {
  @override
  String get id => 'sm2';

  @override
  UserCard schedule(
    UserCard card,
    ReviewRating rating, {
    required DrillType drillType,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();
    final isActiveDrill = drillType == DrillType.cloze ||
        drillType == DrillType.scenario ||
        drillType == DrillType.dictation;

    final q = switch (rating) {
      ReviewRating.again => 1,
      ReviewRating.hard => 3,
      ReviewRating.good => 4,
      ReviewRating.easy => 5,
    };

    double ef = card.easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02));
    ef = math.max(1.3, ef);

    int reps = card.reps;
    int lapses = card.lapses;
    int intervalDays;

    if (rating == ReviewRating.again) {
      reps = 0;
      lapses += 1;
      intervalDays = 0;
    } else {
      reps += 1;
      if (reps == 1) {
        intervalDays = 1;
      } else if (reps == 2) {
        intervalDays = 6;
      } else {
        final mult = rating == ReviewRating.hard
            ? 1.2
            : rating == ReviewRating.easy
                ? ef * 1.3
                : ef;
        intervalDays = math.max(1, (card.intervalDays * mult).round());
      }
    }

    final passedActive = card.activeRecallPassed ||
        (isActiveDrill && rating.value >= ReviewRating.good.value);
    final nextStage = (card.stage == 1 && rating.value >= ReviewRating.good.value)
        ? 2
        : card.stage;

    final nextState = _computeLifecycle(
      intervalDays: intervalDays,
      rating: rating,
      passedActive: passedActive,
    );

    final dueAt = intervalDays == 0
        ? ts.add(const Duration(minutes: 10)).millisecondsSinceEpoch
        : ts.add(Duration(days: intervalDays)).millisecondsSinceEpoch;

    return card.copyWith(
      state: nextState,
      stage: nextStage,
      activeRecallPassed: passedActive,
      easeFactor: ef,
      stability: intervalDays.toDouble(),
      intervalDays: intervalDays,
      reps: reps,
      lapses: lapses,
      dueAt: dueAt,
    );
  }
}

CardLifecycle _computeLifecycle({
  required int intervalDays,
  required ReviewRating rating,
  required bool passedActive,
}) {
  if (rating == ReviewRating.again || intervalDays < 6) {
    return CardLifecycle.learning;
  }
  if (intervalDays >= 21 && passedActive) {
    return CardLifecycle.mastered;
  }
  return CardLifecycle.reviewing;
}
