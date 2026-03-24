import 'dart:math';

import '../../domain/entities/daily_challenge.dart';

class ChallengeService {
  const ChallengeService();

  DailyChallenge generateFor(DateTime date) {
    final int seed = date.year * 10000 + date.month * 100 + date.day;
    final Random random = Random(seed);
    final DailyChallengeType type =
        DailyChallengeType.values[random.nextInt(DailyChallengeType.values.length)];
    switch (type) {
      case DailyChallengeType.flash:
        return DailyChallenge(
          date: DateTime(date.year, date.month, date.day),
          type: type,
          title: '20 cartes flash',
          description: 'Réponds à 20 cartes le plus vite possible sans sacrifier la précision.',
          targetScore: 240,
          seed: seed,
        );
      case DailyChallengeType.runningCount:
        return DailyChallenge(
          date: DateTime(date.year, date.month, date.day),
          type: type,
          title: 'Séquence running count',
          description: 'Une séquence de 12 cartes à suivre sans perdre le compte.',
          targetScore: 1,
          seed: seed,
        );
      case DailyChallengeType.trueCount:
        return DailyChallenge(
          date: DateTime(date.year, date.month, date.day),
          type: type,
          title: '5 conversions true count',
          description: 'Calcule 5 true counts avec arrondi vers zéro.',
          targetScore: 5,
          seed: seed,
        );
    }
  }
}
