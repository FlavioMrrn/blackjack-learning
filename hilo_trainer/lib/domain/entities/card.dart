enum CardSuit {
  clubs('clubs', '♣', 'C'),
  diamonds('diamonds', '♦', 'D'),
  hearts('hearts', '♥', 'H'),
  spades('spades', '♠', 'S');

  const CardSuit(this.assetName, this.symbol, this.shortCode);

  final String assetName;
  final String symbol;
  final String shortCode;
}

enum CardRank {
  ace('ace', 'A', 1),
  two('2', '2', 2),
  three('3', '3', 3),
  four('4', '4', 4),
  five('5', '5', 5),
  six('6', '6', 6),
  seven('7', '7', 7),
  eight('8', '8', 8),
  nine('9', '9', 9),
  ten('10', '10', 10),
  jack('jack', 'J', 11),
  queen('queen', 'Q', 12),
  king('king', 'K', 13);

  const CardRank(this.assetName, this.label, this.sortOrder);

  final String assetName;
  final String label;
  final int sortOrder;
}

class PlayingCard {
  const PlayingCard({
    required this.rank,
    required this.suit,
  });

  final CardRank rank;
  final CardSuit suit;

  String get code => '${rank.label}${suit.shortCode}';

  String get assetPath => 'assets/cards/${rank.assetName}_of_${suit.assetName}.png';
}
