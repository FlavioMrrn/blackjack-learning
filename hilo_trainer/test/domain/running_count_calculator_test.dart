import 'package:flutter_test/flutter_test.dart';
import 'package:hilo_trainer/domain/entities/card.dart';
import 'package:hilo_trainer/domain/usecases/hi_lo_engine.dart';

void main() {
  group('RunningCountCalculator', () {
    const HiLoValueResolver resolver = HiLoValueResolver();
    const RunningCountCalculator calculator = RunningCountCalculator(resolver);

    test('calcule le running count sur une séquence', () {
      final List<PlayingCard> cards = <PlayingCard>[
        const PlayingCard(rank: CardRank.six, suit: CardSuit.hearts),
        const PlayingCard(rank: CardRank.king, suit: CardSuit.spades),
        const PlayingCard(rank: CardRank.four, suit: CardSuit.clubs),
        const PlayingCard(rank: CardRank.nine, suit: CardSuit.diamonds),
      ];

      expect(calculator.calculate(cards), 1);
    });

    test('retourne les cumuls intermédiaires', () {
      final List<PlayingCard> cards = <PlayingCard>[
        const PlayingCard(rank: CardRank.two, suit: CardSuit.hearts),
        const PlayingCard(rank: CardRank.ace, suit: CardSuit.spades),
        const PlayingCard(rank: CardRank.five, suit: CardSuit.clubs),
      ];

      expect(calculator.cumulative(cards), <int>[1, 0, 1]);
    });
  });
}
