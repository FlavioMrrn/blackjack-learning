import 'package:flutter_test/flutter_test.dart';
import 'package:hilo_trainer/domain/entities/card.dart';
import 'package:hilo_trainer/domain/usecases/hi_lo_engine.dart';

void main() {
  group('HiLoValueResolver', () {
    const HiLoValueResolver resolver = HiLoValueResolver();

    test('retourne +1 pour les cartes 2 à 6', () {
      expect(
        resolver.resolve(
          const PlayingCard(rank: CardRank.five, suit: CardSuit.hearts),
        ),
        1,
      );
    });

    test('retourne 0 pour les cartes 7 à 9', () {
      expect(
        resolver.resolve(
          const PlayingCard(rank: CardRank.eight, suit: CardSuit.spades),
        ),
        0,
      );
    });

    test('retourne -1 pour les 10, figures et As', () {
      expect(
        resolver.resolve(
          const PlayingCard(rank: CardRank.ace, suit: CardSuit.clubs),
        ),
        -1,
      );
      expect(
        resolver.resolve(
          const PlayingCard(rank: CardRank.queen, suit: CardSuit.diamonds),
        ),
        -1,
      );
    });
  });
}
