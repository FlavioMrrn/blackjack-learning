import 'dart:math';

import '../entities/card.dart';

class HiLoValueResolver {
  const HiLoValueResolver();

  int resolve(PlayingCard card) {
    switch (card.rank) {
      case CardRank.two:
      case CardRank.three:
      case CardRank.four:
      case CardRank.five:
      case CardRank.six:
        return 1;
      case CardRank.seven:
      case CardRank.eight:
      case CardRank.nine:
        return 0;
      case CardRank.ten:
      case CardRank.jack:
      case CardRank.queen:
      case CardRank.king:
      case CardRank.ace:
        return -1;
    }
  }
}

class DeckGenerator {
  const DeckGenerator();

  List<PlayingCard> generateStandardDeck() {
    return CardSuit.values
        .expand(
          (CardSuit suit) => CardRank.values.map(
            (CardRank rank) => PlayingCard(rank: rank, suit: suit),
          ),
        )
        .toList();
  }
}

class ShoeGenerator {
  const ShoeGenerator(this._deckGenerator);

  final DeckGenerator _deckGenerator;

  List<PlayingCard> generate({
    required int deckCount,
    int? seed,
  }) {
    final List<List<PlayingCard>> decks = List<List<PlayingCard>>.generate(
      deckCount,
      (_) => _deckGenerator.generateStandardDeck(),
    );
    final List<PlayingCard> cards =
        decks.expand((List<PlayingCard> deck) => deck).toList();
    cards.shuffle(Random(seed));
    return cards;
  }
}

class RunningCountCalculator {
  const RunningCountCalculator(this._resolver);

  final HiLoValueResolver _resolver;

  int calculate(Iterable<PlayingCard> cards) {
    return cards.fold<int>(
      0,
      (int sum, PlayingCard card) => sum + _resolver.resolve(card),
    );
  }

  List<int> cumulative(Iterable<PlayingCard> cards) {
    int running = 0;
    return cards.map((PlayingCard card) {
      running += _resolver.resolve(card);
      return running;
    }).toList();
  }
}

class TrueCountCalculator {
  const TrueCountCalculator();

  double decksRemaining({
    required int cardsRemaining,
  }) {
    return cardsRemaining / 52;
  }

  int calculate({
    required int runningCount,
    required double decksRemaining,
  }) {
    if (decksRemaining <= 0) {
      return 0;
    }
    return (runningCount / decksRemaining).truncate();
  }
}
