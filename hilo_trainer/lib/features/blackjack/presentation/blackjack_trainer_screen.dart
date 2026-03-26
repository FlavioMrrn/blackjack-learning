import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../domain/entities/card.dart';
import '../../../domain/entities/session_result.dart';
import '../../../shared/widgets/card_widget.dart';
import '../../../shared/widgets/info_card.dart';

class BlackjackTrainerScreen extends ConsumerStatefulWidget {
  const BlackjackTrainerScreen({super.key});

  @override
  ConsumerState<BlackjackTrainerScreen> createState() => _BlackjackTrainerScreenState();
}

class _BlackjackTrainerScreenState extends ConsumerState<BlackjackTrainerScreen> {
  static const int _deckCount = 6;

  late List<PlayingCard> _shoe;
  final List<_BlackjackHand> _playerHands = <_BlackjackHand>[];
  final List<_RevealLogEntry> _revealLog = <_RevealLogEntry>[];
  late _BlackjackHand _dealerHand;
  int _shoeIndex = 0;
  int _runningCount = 0;
  int _handsPlayed = 0;
  int _correctDecisions = 0;
  int _incorrectDecisions = 0;
  int _activeHandIndex = 0;
  bool _dealerHoleRevealed = false;
  bool _handResolved = false;
  bool _sessionSaved = false;
  late DateTime _sessionStartedAt;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    _sessionStartedAt = DateTime.now();
    _shuffleNewShoe();
    _startNewHand();
  }

  void _shuffleNewShoe() {
    _shoe = ref.read(shoeGeneratorProvider).generate(
          deckCount: _deckCount,
          seed: Random().nextInt(999999),
        );
    _shoeIndex = 0;
    _runningCount = 0;
    _revealLog.clear();
  }

  void _startNewHand() {
    if ((_shoe.length - _shoeIndex) < 60) {
      _shuffleNewShoe();
      _feedback = 'Nouvelle chaussure mélangée.';
    }
    _playerHands
      ..clear()
      ..add(_BlackjackHand(cards: <PlayingCard>[_drawFaceUp(), _drawFaceUp()]));
    _dealerHand = _BlackjackHand(cards: <PlayingCard>[_drawFaceUp(), _drawFaceDown()]);
    _activeHandIndex = 0;
    _dealerHoleRevealed = false;
    _handResolved = false;
    _feedback = _playerHands.first.isBlackjack && _dealerUpCard.rank == CardRank.ace
        ? 'Blackjack naturel. Vérifie quand même le résultat final après révélation du croupier.'
        : 'Conseil initial : ${_currentAdvice.actionLabel.toLowerCase()}.';
    setState(() {});
  }

  PlayingCard _drawFaceUp() {
    final PlayingCard card = _shoe[_shoeIndex++];
    _registerReveal(card);
    return card;
  }

  PlayingCard _drawFaceDown() => _shoe[_shoeIndex++];

  void _registerReveal(PlayingCard card) {
    final int hiLo = ref.read(hiLoValueResolverProvider).resolve(card);
    _runningCount += hiLo;
    _revealLog.insert(
      0,
      _RevealLogEntry(
        card: card,
        hiLoValue: hiLo,
        context: 'Carte révélée',
      ),
    );
  }

  _BlackjackHand get _currentHand => _playerHands[_activeHandIndex];
  PlayingCard get _dealerUpCard => _dealerHand.cards.first;

  int get _cardsRemaining => (_shoe.length - _shoeIndex).clamp(0, _shoe.length);

  int get _trueCount => ref.read(trueCountCalculatorProvider).calculate(
        runningCount: _runningCount,
        decksRemaining: ref.read(trueCountCalculatorProvider).decksRemaining(
              cardsRemaining: _cardsRemaining,
            ),
      );

  _Advice get _currentAdvice =>
      _BasicStrategyAdvisor().recommend(playerHand: _currentHand, dealerUpCard: _dealerUpCard);

  void _applyAction(_PlayerAction action) {
    if (_handResolved) {
      return;
    }
    final _Advice advice = _currentAdvice;
    final bool correct = advice.action == action;
    if (correct) {
      _correctDecisions += 1;
    } else {
      _incorrectDecisions += 1;
    }

    switch (action) {
      case _PlayerAction.hit:
        _currentHand.cards.add(_drawFaceUp());
        if (_currentHand.isBust) {
          _currentHand.stood = true;
          _feedback =
              'Sous-optimale' == '' ? '' : '${correct ? 'Décision correcte' : 'Décision sous-optimale'} • ${advice.reason}';
          _advanceFlow();
        } else {
          _feedback =
              '${correct ? 'Décision correcte' : 'Décision sous-optimale'} • ${advice.reason}';
        }
      case _PlayerAction.stand:
        _currentHand.stood = true;
        _feedback =
            '${correct ? 'Décision correcte' : 'Décision sous-optimale'} • ${advice.reason}';
        _advanceFlow();
      case _PlayerAction.double:
        if (!_currentHand.canDouble) {
          _feedback = 'Double non disponible sur cette main.';
          return;
        }
        _currentHand.cards.add(_drawFaceUp());
        _currentHand.doubled = true;
        _currentHand.stood = true;
        _feedback =
            '${correct ? 'Décision correcte' : 'Décision sous-optimale'} • ${advice.reason}';
        _advanceFlow();
      case _PlayerAction.split:
        if (!_currentHand.canSplit) {
          _feedback = 'Split non disponible sur cette main.';
          return;
        }
        final PlayingCard left = _currentHand.cards.first;
        final PlayingCard right = _currentHand.cards.last;
        _playerHands
          ..removeAt(_activeHandIndex)
          ..insert(
            _activeHandIndex,
            _BlackjackHand(cards: <PlayingCard>[left, _drawFaceUp()], wasSplit: true),
          )
          ..insert(
            _activeHandIndex + 1,
            _BlackjackHand(cards: <PlayingCard>[right, _drawFaceUp()], wasSplit: true),
          );
        _feedback =
            '${correct ? 'Décision correcte' : 'Décision sous-optimale'} • ${advice.reason}';
    }
    setState(() {});
  }

  void _advanceFlow() {
    final int nextHand = _playerHands.indexWhere(
      (_BlackjackHand hand) => !hand.stood && !hand.isBust,
    );
    if (nextHand != -1) {
      _activeHandIndex = nextHand;
      return;
    }
    _playDealer();
    _resolveHand();
  }

  void _playDealer() {
    if (!_dealerHoleRevealed) {
      _dealerHoleRevealed = true;
      _registerReveal(_dealerHand.cards.last);
    }
    while (_dealerHand.bestValue < 17 ||
        (_dealerHand.bestValue == 17 && _dealerHand.isSoft)) {
      _dealerHand.cards.add(_drawFaceUp());
    }
  }

  void _resolveHand() {
    _handResolved = true;
    _handsPlayed += 1;
    final List<String> results = _playerHands.map((_BlackjackHand hand) {
      if (hand.isBust) {
        return 'Main ${hand.label}: bust';
      }
      if (_dealerHand.isBust) {
        return 'Main ${hand.label}: gain, le croupier dépasse';
      }
      if (hand.bestValue > _dealerHand.bestValue) {
        return 'Main ${hand.label}: gain ${hand.bestValue} contre ${_dealerHand.bestValue}';
      }
      if (hand.bestValue < _dealerHand.bestValue) {
        return 'Main ${hand.label}: perte ${hand.bestValue} contre ${_dealerHand.bestValue}';
      }
      return 'Main ${hand.label}: égalité';
    }).toList();
    _feedback = results.join(' • ');
  }

  Future<void> _saveSession() async {
    if (_sessionSaved || (_correctDecisions + _incorrectDecisions) == 0) {
      Navigator.of(context).maybePop();
      return;
    }
    final int totalDecisions = _correctDecisions + _incorrectDecisions;
    final SessionResult result = SessionResult(
      id: 'blackjack-${DateTime.now().millisecondsSinceEpoch}',
      type: SessionType.blackjackCoach,
      startedAt: _sessionStartedAt,
      endedAt: DateTime.now(),
      correctAnswers: _correctDecisions,
      totalAnswers: totalDecisions,
      averageResponseMs: DateTime.now().difference(_sessionStartedAt).inMilliseconds / totalDecisions,
      score: (_correctDecisions * 40) - (_incorrectDecisions * 10),
      bestCombo: _correctDecisions,
      xpEarned: (_handsPlayed * 8) + (_correctDecisions * 5),
      errorsByCard: <String, int>{'decisions': _incorrectDecisions},
      metadata: <String, dynamic>{
        'handsPlayed': _handsPlayed,
        'runningCount': _runningCount,
        'trueCount': _trueCount,
      },
    );
    await ref.read(userStatsProvider.notifier).recordSession(result);
    _sessionSaved = true;
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session blackjack enregistrée dans les statistiques.')),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final _Advice advice = _currentAdvice;
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blackjack coach'),
        actions: <Widget>[
          TextButton(
            onPressed: _saveSession,
            child: const Text('Terminer'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  colors: <Color>[
                    theme.colorScheme.primary.withValues(alpha: 0.92),
                    const Color(0xFF1B1215),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Table pédagogique', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(
                    'Dealer soft 17 tire • assurance désactivée • 6 decks',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  _TableStatRow(
                    items: <_TableStatItem>[
                      _TableStatItem(label: 'Running count', value: _formatSigned(_runningCount)),
                      _TableStatItem(label: 'True count', value: _formatSigned(_trueCount)),
                      _TableStatItem(label: 'Decks restants', value: _formatDecks(_cardsRemaining / 52)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Conseil pédagogique',
              trailing: Chip(label: Text(advice.actionLabel)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(advice.reason),
                  const SizedBox(height: 10),
                  Text(
                    advice.countNote(_trueCount),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Croupier',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _dealerHand.cards.asMap().entries.map((MapEntry<int, PlayingCard> entry) {
                      final bool hideCard = entry.key == 1 && !_dealerHoleRevealed;
                      return hideCard
                          ? _HiddenCardWidget()
                          : PlayingCardWidget(
                              card: entry.value,
                              showValueHint: true,
                              hiLoValue: ref.read(hiLoValueResolverProvider).resolve(entry.value),
                            );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _dealerHoleRevealed ? 'Total croupier : ${_dealerHand.bestValue}' : 'Carte visible : ${_dealerUpCard.rank.label}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._playerHands.asMap().entries.map((MapEntry<int, _BlackjackHand> entry) {
              final bool isActive = entry.key == _activeHandIndex && !_handResolved;
              final _BlackjackHand hand = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: InfoCard(
                  title: 'Joueur • ${hand.label}',
                  trailing: isActive ? const Chip(label: Text('À jouer')) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: hand.cards
                            .map(
                              (PlayingCard card) => PlayingCardWidget(
                                card: card,
                                showValueHint: true,
                                hiLoValue: ref.read(hiLoValueResolverProvider).resolve(card),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        hand.isBust
                            ? 'Bust'
                            : hand.isSoft
                                ? 'Total : ${hand.bestValue} (soft)'
                                : 'Total : ${hand.bestValue}',
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (!_handResolved)
              InfoCard(
                title: 'Actions',
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _applyAction(_PlayerAction.hit),
                            child: const Text('Tirer'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _applyAction(_PlayerAction.stand),
                            child: const Text('Rester'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _currentHand.canDouble ? () => _applyAction(_PlayerAction.double) : null,
                            child: const Text('Doubler'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _currentHand.canSplit ? () => _applyAction(_PlayerAction.split) : null,
                            child: const Text('Split'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: _startNewHand,
                icon: const Icon(Icons.replay_outlined),
                label: const Text('Nouvelle manche'),
              ),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Feedback',
              child: Text(_feedback),
            ),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Statistiques session',
              child: Column(
                children: <Widget>[
                  _SessionLine(label: 'Manches jouées', value: '$_handsPlayed'),
                  _SessionLine(label: 'Bonnes décisions', value: '$_correctDecisions'),
                  _SessionLine(label: 'Décisions sous-optimales', value: '$_incorrectDecisions'),
                  _SessionLine(
                    label: 'Précision conseil',
                    value: (_correctDecisions + _incorrectDecisions) == 0
                        ? '0 %'
                        : '${((_correctDecisions / (_correctDecisions + _incorrectDecisions)) * 100).round()} %',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Historique des cartes révélées',
              child: Column(
                children: _revealLog.take(8).map((_RevealLogEntry entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: Text('${entry.context} • ${entry.card.code}')),
                        Chip(label: Text(_formatSigned(entry.hiLoValue))),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatSigned(int value) => value > 0 ? '+$value' : '$value';

  String _formatDecks(double decks) => decks.toStringAsFixed(1);
}

class _BlackjackHand {
  _BlackjackHand({
    required this.cards,
    this.stood = false,
    this.doubled = false,
    this.wasSplit = false,
  });

  final List<PlayingCard> cards;
  bool stood;
  bool doubled;
  bool wasSplit;

  int get bestValue {
    int total = 0;
    int aces = 0;
    for (final PlayingCard card in cards) {
      if (card.rank == CardRank.ace) {
        aces += 1;
        total += 11;
      } else if (card.rank.sortOrder >= CardRank.ten.sortOrder) {
        total += 10;
      } else {
        total += card.rank.sortOrder;
      }
    }
    while (total > 21 && aces > 0) {
      total -= 10;
      aces -= 1;
    }
    return total;
  }

  bool get isSoft {
    int total = 0;
    int aces = 0;
    for (final PlayingCard card in cards) {
      if (card.rank == CardRank.ace) {
        aces += 1;
        total += 11;
      } else if (card.rank.sortOrder >= CardRank.ten.sortOrder) {
        total += 10;
      } else {
        total += card.rank.sortOrder;
      }
    }
    return total <= 21 && aces > 0;
  }

  bool get isBust => bestValue > 21;
  bool get isBlackjack => cards.length == 2 && bestValue == 21;
  bool get canDouble => cards.length == 2 && !stood;
  bool get canSplit => cards.length == 2 && cards[0].rank == cards[1].rank;
  String get label => wasSplit ? 'split' : 'main';
}

enum _PlayerAction { hit, stand, double, split }

class _Advice {
  const _Advice({
    required this.action,
    required this.reason,
  });

  final _PlayerAction action;
  final String reason;

  String get actionLabel => switch (action) {
        _PlayerAction.hit => 'Tirer',
        _PlayerAction.stand => 'Rester',
        _PlayerAction.double => 'Doubler',
        _PlayerAction.split => 'Split',
      };

  String countNote(int trueCount) {
    if (trueCount >= 2) {
      return 'Le count est favorable ($trueCount), mais le conseil principal reste celui de la basic strategy sur cette version MVP.';
    }
    if (trueCount <= -2) {
      return 'Le count est défavorable ($trueCount). Continue à suivre la discipline plutôt qu’à forcer une intuition.';
    }
    return 'Le count est proche de neutre. Le conseil vient surtout de la basic strategy.';
  }
}

class _BasicStrategyAdvisor {
  _Advice recommend({
    required _BlackjackHand playerHand,
    required PlayingCard dealerUpCard,
  }) {
    final int dealer = _dealerValue(dealerUpCard);
    if (playerHand.canSplit) {
      final CardRank pairRank = playerHand.cards.first.rank;
      if (pairRank == CardRank.ace || pairRank == CardRank.eight) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Une paire de As ou de 8 se split dans cette version pédagogique de la stratégie de base.',
        );
      }
      if (pairRank == CardRank.ten ||
          pairRank == CardRank.jack ||
          pairRank == CardRank.queen ||
          pairRank == CardRank.king) {
        return const _Advice(
          action: _PlayerAction.stand,
          reason: 'Une paire de 10 vaut déjà 20. La conserver est meilleur que la casser.',
        );
      }
      if (pairRank == CardRank.nine && dealer != 7 && dealer < 10 && dealer != 1) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Les 9 se split contre la plupart des cartes moyennes du croupier.',
        );
      }
      if (pairRank == CardRank.seven && dealer <= 7) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Les 7 se split contre une carte faible à moyenne du croupier.',
        );
      }
      if ((pairRank == CardRank.two || pairRank == CardRank.three) && dealer <= 7 && dealer >= 2) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Les petites paires se split contre 2 à 7 pour créer deux mains jouables.',
        );
      }
      if (pairRank == CardRank.six && dealer <= 6 && dealer >= 2) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Les 6 se split contre une carte faible du croupier.',
        );
      }
      if (pairRank == CardRank.four && dealer >= 5 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.split,
          reason: 'Les 4 se split surtout contre 5 ou 6 dans cette version simplifiée.',
        );
      }
    }

    if (playerHand.isSoft && playerHand.cards.length == 2) {
      final int softTotal = playerHand.bestValue;
      if ((softTotal == 13 || softTotal == 14) && dealer >= 5 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.double,
          reason: 'Soft 13-14 double contre 5 ou 6 du croupier.',
        );
      }
      if ((softTotal == 15 || softTotal == 16) && dealer >= 4 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.double,
          reason: 'Soft 15-16 double contre 4 à 6 du croupier.',
        );
      }
      if (softTotal == 17 && dealer >= 3 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.double,
          reason: 'Soft 17 double contre 3 à 6.',
        );
      }
      if (softTotal == 18) {
        if (dealer >= 3 && dealer <= 6) {
          return const _Advice(
            action: _PlayerAction.double,
            reason: 'Soft 18 double contre 3 à 6.',
          );
        }
        if (dealer == 2 || dealer == 7 || dealer == 8) {
          return const _Advice(
            action: _PlayerAction.stand,
            reason: 'Soft 18 reste contre 2, 7 ou 8.',
          );
        }
        return const _Advice(
          action: _PlayerAction.hit,
          reason: 'Soft 18 tire contre 9, 10 ou As.',
        );
      }
      if (softTotal >= 19) {
        return const _Advice(
          action: _PlayerAction.stand,
          reason: 'Soft 19 ou plus se garde.',
        );
      }
      return const _Advice(
        action: _PlayerAction.hit,
        reason: 'Les petits soft totals cherchent encore à s’améliorer.',
      );
    }

    final int total = playerHand.bestValue;
    if (playerHand.cards.length == 2 && total == 11) {
      return const _Advice(
        action: _PlayerAction.double,
        reason: '11 double presque toujours dans cette configuration.',
      );
    }
    if (playerHand.cards.length == 2 && total == 10 && dealer <= 9) {
      return const _Advice(
        action: _PlayerAction.double,
        reason: '10 double contre 2 à 9.',
      );
    }
    if (playerHand.cards.length == 2 && total == 9 && dealer >= 3 && dealer <= 6) {
      return const _Advice(
        action: _PlayerAction.double,
        reason: '9 double contre 3 à 6.',
      );
    }
    if (total >= 17) {
      return const _Advice(
        action: _PlayerAction.stand,
        reason: '17 ou plus reste.',
      );
    }
    if (total >= 13 && total <= 16) {
      if (dealer >= 2 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.stand,
          reason: '13 à 16 reste contre une carte faible du croupier.',
        );
      }
      return const _Advice(
        action: _PlayerAction.hit,
        reason: '13 à 16 tire contre une carte forte du croupier.',
      );
    }
    if (total == 12) {
      if (dealer >= 4 && dealer <= 6) {
        return const _Advice(
          action: _PlayerAction.stand,
          reason: '12 reste contre 4 à 6.',
        );
      }
      return const _Advice(
        action: _PlayerAction.hit,
        reason: '12 tire contre 2, 3 et 7 à As.',
      );
    }
    return const _Advice(
      action: _PlayerAction.hit,
      reason: '11 ou moins se joue en tirant, sauf opportunité claire de doubler.',
    );
  }

  int _dealerValue(PlayingCard card) {
    if (card.rank == CardRank.ace) {
      return 1;
    }
    if (card.rank.sortOrder >= CardRank.ten.sortOrder) {
      return 10;
    }
    return card.rank.sortOrder;
  }
}

class _RevealLogEntry {
  const _RevealLogEntry({
    required this.card,
    required this.hiLoValue,
    required this.context,
  });

  final PlayingCard card;
  final int hiLoValue;
  final String context;
}

class _HiddenCardWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      height: 220,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(child: Icon(Icons.style_outlined, size: 42)),
    );
  }
}

class _TableStatItem {
  const _TableStatItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class _TableStatRow extends StatelessWidget {
  const _TableStatRow({required this.items});

  final List<_TableStatItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items
          .map(
            (_TableStatItem item) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(item.label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                      const SizedBox(height: 6),
                      Text(item.value, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SessionLine extends StatelessWidget {
  const _SessionLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
