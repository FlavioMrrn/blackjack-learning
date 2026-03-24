import '../../domain/entities/card.dart';

class FlashDrillConfig {
  const FlashDrillConfig({
    required this.timeLimitSeconds,
    required this.maxCards,
    required this.showHints,
  });

  final int? timeLimitSeconds;
  final int? maxCards;
  final bool showHints;
}

class RunningCountConfig {
  const RunningCountConfig({
    required this.cardCount,
    required this.autoAdvance,
    required this.hidePreviousCards,
    required this.speedMs,
  });

  final int cardCount;
  final bool autoAdvance;
  final bool hidePreviousCards;
  final int speedMs;
}

class RunningCountExerciseResult {
  const RunningCountExerciseResult({
    required this.cards,
    required this.cumulativeCounts,
    required this.expectedCount,
    required this.userAnswer,
    required this.duration,
  });

  final List<PlayingCard> cards;
  final List<int> cumulativeCounts;
  final int expectedCount;
  final int userAnswer;
  final Duration duration;
}

class TrueCountConfig {
  const TrueCountConfig({
    required this.rounds,
    required this.multipleChoice,
  });

  final int rounds;
  final bool multipleChoice;
}

class TrueCountQuestion {
  const TrueCountQuestion({
    required this.runningCount,
    required this.decksRemaining,
    required this.correctAnswer,
    required this.options,
  });

  final int runningCount;
  final double decksRemaining;
  final int correctAnswer;
  final List<int> options;
}

class ShoeSimulatorConfig {
  const ShoeSimulatorConfig({
    required this.deckCount,
    required this.penetration,
  });

  final int deckCount;
  final double penetration;
}
