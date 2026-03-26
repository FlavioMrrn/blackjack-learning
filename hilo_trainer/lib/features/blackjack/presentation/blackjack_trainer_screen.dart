import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../domain/entities/card.dart';
import '../../../domain/entities/session_result.dart';

class BlackjackTrainerScreen extends ConsumerStatefulWidget {
  const BlackjackTrainerScreen({super.key});

  @override
  ConsumerState<BlackjackTrainerScreen> createState() => _BlackjackTrainerScreenState();
}

class _BlackjackTrainerScreenState extends ConsumerState<BlackjackTrainerScreen> {
  static const int _deckCount = 6;

  late List<PlayingCard> _shoe;
  late _BlackjackHand _dealerHand;
  final List<_BlackjackHand> _playerHands = <_BlackjackHand>[];
  final List<_RevealLogEntry> _revealLog = <_RevealLogEntry>[];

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
  _DecisionFeedback? _lastDecisionFeedback;
  String _handSummary = 'Nouvelle session de coaching.';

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
      _handSummary = 'Nouvelle chaussure melangee.';
    }
    _playerHands
      ..clear()
      ..add(_BlackjackHand(cards: <PlayingCard>[_drawFaceUp(), _drawFaceUp()]));
    _dealerHand = _BlackjackHand(cards: <PlayingCard>[_drawFaceUp(), _drawFaceDown()]);
    _activeHandIndex = 0;
    _dealerHoleRevealed = false;
    _handResolved = false;
    _lastDecisionFeedback = null;
    _handSummary = _playerHands.first.isBlackjack
        ? 'Blackjack naturel. Attends la revelation du croupier.'
        : _currentAdvice.summary;
    setState(() {});
  }

  PlayingCard _drawFaceUp() {
    final PlayingCard card = _shoe[_shoeIndex++];
    _registerReveal(card, 'Carte revelee');
    return card;
  }

  PlayingCard _drawFaceDown() => _shoe[_shoeIndex++];

  void _registerReveal(PlayingCard card, String context) {
    final int hiLo = ref.read(hiLoValueResolverProvider).resolve(card);
    _runningCount += hiLo;
    _revealLog.insert(0, _RevealLogEntry(card: card, hiLoValue: hiLo, context: context));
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
  _Advice get _currentAdvice => _BasicStrategyAdvisor().recommend(
        playerHand: _currentHand,
        dealerUpCard: _dealerUpCard,
        trueCount: _trueCount,
      );

  void _advanceFlow() {
    final int nextHand = _playerHands.indexWhere(
      (_BlackjackHand hand) => !hand.stood && !hand.isBust,
    );
    if (nextHand != -1) {
      _activeHandIndex = nextHand;
      _handSummary = 'Passe a la main ${nextHand + 1}.';
      return;
    }
    _playDealer();
    _resolveHand();
  }

  void _playDealer() {
    if (!_dealerHoleRevealed) {
      _dealerHoleRevealed = true;
      _registerReveal(_dealerHand.cards.last, 'Hole card revelee');
    }
    while (_dealerHand.bestValue < 17 ||
        (_dealerHand.bestValue == 17 && _dealerHand.isSoft)) {
      _dealerHand.cards.add(_drawFaceUp());
    }
  }

  void _resolveHand() {
    _handResolved = true;
    _handsPlayed += 1;
    _handSummary = _playerHands.asMap().entries.map((MapEntry<int, _BlackjackHand> entry) {
      final int i = entry.key + 1;
      final _BlackjackHand hand = entry.value;
      if (hand.isBust) return 'Main $i perdue par depassement';
      if (_dealerHand.isBust) return 'Main $i gagnee, le croupier depasse';
      if (hand.bestValue > _dealerHand.bestValue) return 'Main $i gagnee';
      if (hand.bestValue < _dealerHand.bestValue) return 'Main $i perdue';
      return 'Main $i push';
    }).join(' • ');
  }

  void _applyAction(_PlayerAction action) {
    if (_handResolved) {
      return;
    }
    final _Advice advice = _currentAdvice;
    final bool isCorrect = advice.action == action;
    if (isCorrect) {
      _correctDecisions += 1;
    } else {
      _incorrectDecisions += 1;
    }
    _lastDecisionFeedback = _DecisionFeedback(
      title: isCorrect ? 'Bonne decision' : 'Decision sous-optimale',
      message: isCorrect
          ? 'Tu as suivi la recommandation ${advice.ruleLabel.toLowerCase()}.'
          : 'La recommandation etait ${advice.actionLabel.toLowerCase()}. ${advice.why}',
      isPositive: isCorrect,
    );
    if (action == _PlayerAction.hit) {
      _currentHand.cards.add(_drawFaceUp());
      if (_currentHand.isBust) {
        _currentHand.stood = true;
        _advanceFlow();
      } else {
        _handSummary = 'La main reste active. Nouvelle decision a prendre.';
      }
    } else if (action == _PlayerAction.stand) {
      _currentHand.stood = true;
      _advanceFlow();
    } else if (action == _PlayerAction.double) {
      if (!_currentHand.canDouble) {
        _lastDecisionFeedback = const _DecisionFeedback(
          title: 'Action indisponible',
          message: 'Le double n est possible que sur deux cartes actives.',
          isPositive: false,
        );
        setState(() {});
        return;
      }
      _currentHand.cards.add(_drawFaceUp());
      _currentHand.doubled = true;
      _currentHand.stood = true;
      _advanceFlow();
    } else {
      if (!_currentHand.canSplit) {
        _lastDecisionFeedback = const _DecisionFeedback(
          title: 'Action indisponible',
          message: 'Le split demande une paire sur la main active.',
          isPositive: false,
        );
        setState(() {});
        return;
      }
      final PlayingCard left = _currentHand.cards.first;
      final PlayingCard right = _currentHand.cards.last;
      _playerHands
        ..removeAt(_activeHandIndex)
        ..insert(_activeHandIndex, _BlackjackHand(cards: <PlayingCard>[left, _drawFaceUp()], wasSplit: true))
        ..insert(_activeHandIndex + 1, _BlackjackHand(cards: <PlayingCard>[right, _drawFaceUp()], wasSplit: true));
      _handSummary = 'Split effectue. Joue maintenant la premiere main issue du split.';
    }
    setState(() {});
  }

  Future<void> _saveSession() async {
    final int totalDecisions = _correctDecisions + _incorrectDecisions;
    if (_sessionSaved || totalDecisions == 0) {
      Navigator.of(context).maybePop();
      return;
    }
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
      const SnackBar(content: Text('Session blackjack enregistree dans les statistiques.')),
    );
    Navigator.of(context).maybePop();
  }

  void _openDetailsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext context) {
        final int totalDecisions = _correctDecisions + _incorrectDecisions;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Details de session', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                _MetricGrid(
                  metrics: <_MetricItem>[
                    _MetricItem(label: 'Manches', value: '$_handsPlayed'),
                    _MetricItem(label: 'Bonnes', value: '$_correctDecisions'),
                    _MetricItem(label: 'Erreurs', value: '$_incorrectDecisions'),
                    _MetricItem(
                      label: 'Precision',
                      value: totalDecisions == 0 ? '0 %' : '${((_correctDecisions / totalDecisions) * 100).round()} %',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Cartes recemment revelees', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _revealLog.take(10).length,
                    separatorBuilder: (_, __) => const Divider(height: 14),
                    itemBuilder: (BuildContext context, int index) {
                      final _RevealLogEntry entry = _revealLog[index];
                      return Row(
                        children: <Widget>[
                          Expanded(child: Text('${entry.context} • ${entry.card.code}')),
                          _CountChip(value: entry.hiLoValue),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final _Advice advice = _currentAdvice;
    final int totalDecisions = _correctDecisions + _incorrectDecisions;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blackjack coach'),
        actions: <Widget>[
          IconButton(
            onPressed: _openDetailsSheet,
            icon: const Icon(Icons.tune_outlined),
            tooltip: 'Details',
          ),
          TextButton(onPressed: _saveSession, child: const Text('Terminer')),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: <Widget>[
              _TrainingHeader(
                runningCount: _runningCount,
                trueCount: _trueCount,
                handsPlayed: _handsPlayed,
                accuracy: totalDecisions == 0 ? 0 : _correctDecisions / totalDecisions,
              ),
              const SizedBox(height: 12),
              _RecommendationPanel(
                advice: advice,
                handSummary: _handSummary,
                onShowDetails: _openDetailsSheet,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _BlackjackTableView(
                  dealerHand: _dealerHand,
                  playerHands: _playerHands,
                  activeHandIndex: _activeHandIndex,
                  dealerHoleRevealed: _dealerHoleRevealed,
                  handResolved: _handResolved,
                  hiLoResolver: ref.read(hiLoValueResolverProvider).resolve,
                  feedback: _lastDecisionFeedback,
                ),
              ),
              const SizedBox(height: 12),
              if (_handResolved)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _startNewHand,
                    icon: const Icon(Icons.replay_outlined),
                    label: const Text('Nouvelle manche'),
                  ),
                )
              else
                _ActionBar(
                  advice: advice,
                  currentHand: _currentHand,
                  onAction: _applyAction,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingHeader extends StatelessWidget {
  const _TrainingHeader({
    required this.runningCount,
    required this.trueCount,
    required this.handsPlayed,
    required this.accuracy,
  });

  final int runningCount;
  final int trueCount;
  final int handsPlayed;
  final double accuracy;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.96),
            const Color(0xFF140F11),
          ],
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: _MetricGrid(
        metrics: <_MetricItem>[
          _MetricItem(label: 'Running', value: runningCount > 0 ? '+$runningCount' : '$runningCount'),
          _MetricItem(label: 'True', value: trueCount > 0 ? '+$trueCount' : '$trueCount'),
          _MetricItem(label: 'Manches', value: '$handsPlayed'),
          _MetricItem(label: 'Precision', value: '${(accuracy * 100).round()} %'),
        ],
        dark: true,
      ),
    );
  }
}

class _RecommendationPanel extends StatelessWidget {
  const _RecommendationPanel({
    required this.advice,
    required this.handSummary,
    required this.onShowDetails,
  });

  final _Advice advice;
  final String handSummary;
  final VoidCallback onShowDetails;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Meilleure decision : ${advice.actionLabel}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Recommande',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(advice.summary, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _InfoPill(label: 'Regle', value: advice.ruleLabel),
              _InfoPill(label: 'Main', value: advice.playerSnapshot),
              _InfoPill(label: 'Croupier', value: advice.dealerSnapshot),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            handSummary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text('Pourquoi ?', style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(
                advice.why,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              children: <Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(advice.countMessage),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onShowDetails,
                    child: const Text('Voir les details de session'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlackjackTableView extends StatelessWidget {
  const _BlackjackTableView({
    required this.dealerHand,
    required this.playerHands,
    required this.activeHandIndex,
    required this.dealerHoleRevealed,
    required this.handResolved,
    required this.hiLoResolver,
    required this.feedback,
  });

  final _BlackjackHand dealerHand;
  final List<_BlackjackHand> playerHands;
  final int activeHandIndex;
  final bool dealerHoleRevealed;
  final bool handResolved;
  final int Function(PlayingCard card) hiLoResolver;
  final _DecisionFeedback? feedback;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161012),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: <Widget>[
          _HandPanel(
            title: 'Croupier',
            subtitle: dealerHoleRevealed
                ? 'Total ${dealerHand.bestValue}'
                : 'Carte visible ${dealerHand.cards.first.rank.label}',
            cards: dealerHand.cards,
            hideSecondCard: !dealerHoleRevealed,
            hiLoResolver: hiLoResolver,
            highlight: false,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Column(
              children: playerHands.asMap().entries.map((MapEntry<int, _BlackjackHand> entry) {
                final int index = entry.key;
                final _BlackjackHand hand = entry.value;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: index == playerHands.length - 1 ? 0 : 10),
                    child: _HandPanel(
                      title: playerHands.length == 1 ? 'Votre main' : 'Main ${index + 1}',
                      subtitle: hand.isBust
                          ? 'Bust'
                          : hand.isSoft
                              ? 'Total ${hand.bestValue} soft'
                              : 'Total ${hand.bestValue}',
                      cards: hand.cards,
                      hideSecondCard: false,
                      hiLoResolver: hiLoResolver,
                      highlight: !handResolved && index == activeHandIndex,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (feedback != null) ...<Widget>[
            const SizedBox(height: 12),
            _FeedbackBanner(feedback: feedback!),
          ],
        ],
      ),
    );
  }
}

class _HandPanel extends StatelessWidget {
  const _HandPanel({
    required this.title,
    required this.subtitle,
    required this.cards,
    required this.hideSecondCard,
    required this.hiLoResolver,
    required this.highlight,
  });

  final String title;
  final String subtitle;
  final List<PlayingCard> cards;
  final bool hideSecondCard;
  final int Function(PlayingCard card) hiLoResolver;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlight
              ? Theme.of(context).colorScheme.primary
              : Colors.white.withValues(alpha: 0.08),
          width: highlight ? 1.4 : 1,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                ),
              ),
              if (highlight)
                const _SmallBadge(
                  text: 'A jouer',
                  color: Color(0xFFE1455C),
                  textColor: Colors.white,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = max(68, min(84, (constraints.maxWidth - 16) / max(cards.length, 2)));
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: cards.asMap().entries.map((MapEntry<int, PlayingCard> entry) {
                      final bool hidden = hideSecondCard && entry.key == 1;
                      return _CompactCard(
                        card: entry.value,
                        width: width,
                        hidden: hidden,
                        hiLoValue: hidden ? null : hiLoResolver(entry.value),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.advice,
    required this.currentHand,
    required this.onAction,
  });

  final _Advice advice;
  final _BlackjackHand currentHand;
  final ValueChanged<_PlayerAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  label: 'Tirer',
                  icon: Icons.add_outlined,
                  recommended: advice.action == _PlayerAction.hit,
                  enabled: true,
                  onPressed: () => onAction(_PlayerAction.hit),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  label: 'Rester',
                  icon: Icons.pan_tool_outlined,
                  recommended: advice.action == _PlayerAction.stand,
                  enabled: true,
                  onPressed: () => onAction(_PlayerAction.stand),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  label: 'Doubler',
                  icon: Icons.trending_up_outlined,
                  recommended: advice.action == _PlayerAction.double,
                  enabled: currentHand.canDouble,
                  onPressed: () => onAction(_PlayerAction.double),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionButton(
                  label: 'Split',
                  icon: Icons.call_split_outlined,
                  recommended: advice.action == _PlayerAction.split,
                  enabled: currentHand.canSplit,
                  onPressed: () => onAction(_PlayerAction.split),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.recommended,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool recommended;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: recommended
            ? <BoxShadow>[
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: recommended ? scheme.primary : scheme.surface,
                foregroundColor: recommended ? scheme.onPrimary : scheme.onSurface,
                disabledBackgroundColor: scheme.surfaceContainerHighest,
                disabledForegroundColor: scheme.onSurfaceVariant,
                minimumSize: const Size.fromHeight(58),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                side: BorderSide(
                  color: recommended ? scheme.secondary.withValues(alpha: 0.55) : scheme.outlineVariant,
                ),
              ),
              onPressed: enabled ? onPressed : null,
              icon: Icon(icon, size: 20),
              label: Text(label),
            ),
          ),
          if (recommended)
            const Positioned(
              top: 6,
              right: 6,
              child: _SmallBadge(
                text: 'Reco',
                color: Color(0xFFD9B15A),
                textColor: Color(0xFF241300),
              ),
            ),
        ],
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.feedback});

  final _DecisionFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final Color background = feedback.isPositive ? const Color(0xFF163527) : const Color(0xFF40191C);
    final Color accent = feedback.isPositive ? const Color(0xFF71D1AE) : const Color(0xFFE1455C);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          Icon(feedback.isPositive ? Icons.check_circle_outline : Icons.info_outline, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(feedback.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(feedback.message, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({
    required this.card,
    required this.width,
    required this.hidden,
    required this.hiLoValue,
  });

  final PlayingCard card;
  final double width;
  final bool hidden;
  final int? hiLoValue;

  @override
  Widget build(BuildContext context) {
    final double height = width * 1.45;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: hidden ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.white,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: <Widget>[
            if (hidden)
              Container(
                color: const Color(0xFF2A2021),
                child: const Center(child: Icon(Icons.style_outlined, color: Colors.white70, size: 26)),
              )
            else
              Positioned.fill(
                child: Image.asset(
                  card.assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                    return Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(card.rank.label, style: Theme.of(context).textTheme.titleSmall),
                          const Spacer(),
                          Text(card.suit.symbol, style: Theme.of(context).textTheme.headlineSmall),
                        ],
                      ),
                    );
                  },
                ),
              ),
            if (!hidden && hiLoValue != null)
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    hiLoValue! > 0 ? '+$hiLoValue' : '$hiLoValue',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({
    required this.metrics,
    this.dark = false,
  });

  final List<_MetricItem> metrics;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: metrics.map((_MetricItem item) {
        return SizedBox(
          width: 74,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: dark ? Colors.white70 : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: dark ? Colors.white : null,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text('$label : $value', style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.text,
    required this.color,
    required this.textColor,
  });

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(value > 0 ? '+$value' : '$value'),
    );
  }
}

class _MetricItem {
  const _MetricItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class _DecisionFeedback {
  const _DecisionFeedback({
    required this.title,
    required this.message,
    required this.isPositive,
  });

  final String title;
  final String message;
  final bool isPositive;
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

class _Advice {
  const _Advice({
    required this.action,
    required this.summary,
    required this.why,
    required this.ruleLabel,
    required this.playerSnapshot,
    required this.dealerSnapshot,
    required this.countMessage,
  });

  final _PlayerAction action;
  final String summary;
  final String why;
  final String ruleLabel;
  final String playerSnapshot;
  final String dealerSnapshot;
  final String countMessage;

  String get actionLabel => switch (action) {
        _PlayerAction.hit => 'Tirer',
        _PlayerAction.stand => 'Rester',
        _PlayerAction.double => 'Doubler',
        _PlayerAction.split => 'Split',
      };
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

  String get snapshot {
    if (canSplit) {
      return 'Paire de ${cards.first.rank.label}';
    }
    if (isSoft) {
      return 'Soft $bestValue';
    }
    return '$bestValue';
  }
}

enum _PlayerAction { hit, stand, double, split }

class _BasicStrategyAdvisor {
  _Advice recommend({
    required _BlackjackHand playerHand,
    required PlayingCard dealerUpCard,
    required int trueCount,
  }) {
    final int dealer = _dealerValue(dealerUpCard);
    final String dealerLabel = dealerUpCard.rank == CardRank.ace ? 'As' : dealerUpCard.rank.label;
    _PlayerAction action = _PlayerAction.hit;
    String why = '';
    const String ruleLabel = 'Basic strategy';

    if (playerHand.canSplit) {
      final CardRank pairRank = playerHand.cards.first.rank;
      if (pairRank == CardRank.ace || pairRank == CardRank.eight) {
        action = _PlayerAction.split;
        why = 'Une paire de As ou de 8 doit etre separee pour creer deux spots plus jouables.';
      } else if (pairRank == CardRank.ten ||
          pairRank == CardRank.jack ||
          pairRank == CardRank.queen ||
          pairRank == CardRank.king) {
        action = _PlayerAction.stand;
        why = 'Une paire de 10 vaut deja 20. La conserver est meilleur que la casser.';
      } else if (pairRank == CardRank.nine && dealer != 7 && dealer < 10 && dealer != 1) {
        action = _PlayerAction.split;
        why = 'Les 9 se split contre la plupart des cartes moyennes du croupier.';
      } else if (pairRank == CardRank.seven && dealer <= 7) {
        action = _PlayerAction.split;
        why = 'Les 7 se split contre une carte faible a moyenne du croupier.';
      } else if ((pairRank == CardRank.two || pairRank == CardRank.three) &&
          dealer >= 2 &&
          dealer <= 7) {
        action = _PlayerAction.split;
        why = 'Les petites paires se split contre 2 a 7 pour creer deux mains jouables.';
      } else if (pairRank == CardRank.six && dealer >= 2 && dealer <= 6) {
        action = _PlayerAction.split;
        why = 'Les 6 se split contre une carte faible du croupier.';
      } else if (pairRank == CardRank.four && dealer >= 5 && dealer <= 6) {
        action = _PlayerAction.split;
        why = 'Les 4 se split surtout contre 5 ou 6 dans cette version simplifiee.';
      }
    }

    if (why.isEmpty && playerHand.isSoft && playerHand.cards.length == 2) {
      final int total = playerHand.bestValue;
      if ((total == 13 || total == 14) && dealer >= 5 && dealer <= 6) {
        action = _PlayerAction.double;
        why = 'Soft 13-14 double contre 5 ou 6.';
      } else if ((total == 15 || total == 16) && dealer >= 4 && dealer <= 6) {
        action = _PlayerAction.double;
        why = 'Soft 15-16 double contre 4 a 6.';
      } else if (total == 17 && dealer >= 3 && dealer <= 6) {
        action = _PlayerAction.double;
        why = 'Soft 17 double contre 3 a 6.';
      } else if (total == 18 && dealer >= 3 && dealer <= 6) {
        action = _PlayerAction.double;
        why = 'Soft 18 double contre 3 a 6.';
      } else if (total == 18 && (dealer == 2 || dealer == 7 || dealer == 8)) {
        action = _PlayerAction.stand;
        why = 'Soft 18 reste contre 2, 7 ou 8.';
      } else if (total == 18) {
        action = _PlayerAction.hit;
        why = 'Soft 18 tire contre 9, 10 ou As.';
      } else if (total >= 19) {
        action = _PlayerAction.stand;
        why = 'Soft 19 ou plus se garde.';
      } else {
        action = _PlayerAction.hit;
        why = 'Les petits soft totals cherchent encore a s ameliorer.';
      }
    }

    if (why.isEmpty) {
      final int total = playerHand.bestValue;
      if (playerHand.cards.length == 2 && total == 11) {
        action = _PlayerAction.double;
        why = '11 double presque toujours dans cette configuration.';
      } else if (playerHand.cards.length == 2 && total == 10 && dealer <= 9) {
        action = _PlayerAction.double;
        why = '10 double contre 2 a 9.';
      } else if (playerHand.cards.length == 2 && total == 9 && dealer >= 3 && dealer <= 6) {
        action = _PlayerAction.double;
        why = '9 double contre 3 a 6.';
      } else if (total >= 17) {
        action = _PlayerAction.stand;
        why = '17 ou plus reste.';
      } else if (total >= 13 && total <= 16) {
        if (dealer >= 2 && dealer <= 6) {
          action = _PlayerAction.stand;
          why = '13 a 16 reste contre une carte faible du croupier.';
        } else {
          action = _PlayerAction.hit;
          why = '13 a 16 tire contre une carte forte du croupier.';
        }
      } else if (total == 12) {
        if (dealer >= 4 && dealer <= 6) {
          action = _PlayerAction.stand;
          why = '12 reste contre 4 a 6.';
        } else {
          action = _PlayerAction.hit;
          why = '12 tire contre 2, 3 et 7 a As.';
        }
      } else {
        action = _PlayerAction.hit;
        why = '11 ou moins se joue en tirant, sauf opportunite claire de doubler.';
      }
    }

    final String countMessage = trueCount >= 3
        ? 'Le true count est eleve ($trueCount), mais cette version garde ici la recommandation standard.'
        : trueCount <= -2
            ? 'Le true count est defavorable ($trueCount), sans justification suffisante pour devier.'
            : 'Le count actuel ne change pas cette recommandation.';

    return _Advice(
      action: action,
      summary: 'Vous avez ${playerHand.snapshot} contre $dealerLabel, donc ${_verb(action)} est la ligne recommandee.',
      why: why,
      ruleLabel: ruleLabel,
      playerSnapshot: playerHand.snapshot,
      dealerSnapshot: dealerLabel,
      countMessage: countMessage,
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

  String _verb(_PlayerAction action) {
    switch (action) {
      case _PlayerAction.hit:
        return 'tirer';
      case _PlayerAction.stand:
        return 'rester';
      case _PlayerAction.double:
        return 'doubler';
      case _PlayerAction.split:
        return 'splitter';
    }
  }
}
