import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../domain/entities/card.dart';
import '../../../../domain/entities/session_result.dart';
import '../../../../shared/models/drill_models.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/info_card.dart';

class RunningCountSetupScreen extends StatefulWidget {
  const RunningCountSetupScreen({super.key});

  @override
  State<RunningCountSetupScreen> createState() => _RunningCountSetupScreenState();
}

class _RunningCountSetupScreenState extends State<RunningCountSetupScreen> {
  int _cardCount = 10;
  bool _auto = false;
  bool _hidePrevious = false;
  int _speedMs = 1200;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup running count')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            InfoCard(
              title: 'Paramètres',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  DropdownButtonFormField<int>(
                    value: _cardCount,
                    decoration: const InputDecoration(labelText: 'Nombre de cartes'),
                    items: const <DropdownMenuItem<int>>[
                      DropdownMenuItem(value: 5, child: Text('5 cartes')),
                      DropdownMenuItem(value: 10, child: Text('10 cartes')),
                      DropdownMenuItem(value: 20, child: Text('20 cartes')),
                    ],
                    onChanged: (int? value) => setState(() => _cardCount = value ?? 10),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _speedMs,
                    decoration: const InputDecoration(labelText: 'Vitesse auto'),
                    items: const <DropdownMenuItem<int>>[
                      DropdownMenuItem(value: 1600, child: Text('Lente')),
                      DropdownMenuItem(value: 1200, child: Text('Moyenne')),
                      DropdownMenuItem(value: 800, child: Text('Rapide')),
                    ],
                    onChanged: (int? value) => setState(() => _speedMs = value ?? 1200),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _auto,
                    title: const Text('Défilement automatique'),
                    onChanged: (bool value) => setState(() => _auto = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _hidePrevious,
                    title: const Text('Masquer les anciennes cartes'),
                    onChanged: (bool value) => setState(() => _hidePrevious = value),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      context.push(
                        '/training/running/play',
                        extra: RunningCountConfig(
                          cardCount: _cardCount,
                          autoAdvance: _auto,
                          hidePreviousCards: _hidePrevious,
                          speedMs: _speedMs,
                        ),
                      );
                    },
                    child: const Text('Démarrer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RunningCountPlayScreen extends ConsumerStatefulWidget {
  const RunningCountPlayScreen({
    required this.config,
    super.key,
  });

  final RunningCountConfig config;

  @override
  ConsumerState<RunningCountPlayScreen> createState() => _RunningCountPlayScreenState();
}

class _RunningCountPlayScreenState extends ConsumerState<RunningCountPlayScreen> {
  late final List<PlayingCard> _cards;
  late final List<int> _cumulative;
  final TextEditingController _controller = TextEditingController();
  Timer? _timer;
  int _visibleCount = 1;
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    final List<PlayingCard> shoe = ref.read(shoeGeneratorProvider).generate(
          deckCount: 2,
          seed: Random().nextInt(99999),
        );
    _cards = shoe.take(widget.config.cardCount).toList();
    _cumulative = ref.read(runningCountCalculatorProvider).cumulative(_cards);
    _startedAt = DateTime.now();
    if (widget.config.autoAdvance) {
      _timer = Timer.periodic(Duration(milliseconds: widget.config.speedMs), (Timer timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_visibleCount >= widget.config.cardCount) {
          timer.cancel();
          return;
        }
        setState(() => _visibleCount += 1);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool revealInput = _visibleCount >= widget.config.cardCount;
    final List<PlayingCard> visibleCards = widget.config.hidePreviousCards
        ? <PlayingCard>[_cards[_visibleCount - 1]]
        : _cards.take(_visibleCount).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Running count')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            const Text('Observe la séquence puis saisis le running count final.'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: visibleCards.map((PlayingCard card) => PlayingCardWidget(card: card)).toList(),
            ),
            const SizedBox(height: 20),
            if (!revealInput && !widget.config.autoAdvance)
              ElevatedButton(
                onPressed: () => setState(() => _visibleCount += 1),
                child: const Text('Carte suivante'),
              ),
            if (revealInput) ...<Widget>[
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Ton running count final'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final int answer = int.tryParse(_controller.text) ?? 0;
                  context.push(
                    '/training/running/correction',
                    extra: RunningCountExerciseResult(
                      cards: _cards,
                      cumulativeCounts: _cumulative,
                      expectedCount: _cumulative.last,
                      userAnswer: answer,
                      duration: DateTime.now().difference(_startedAt),
                    ),
                  );
                },
                child: const Text('Voir la correction'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RunningCountCorrectionScreen extends ConsumerWidget {
  const RunningCountCorrectionScreen({
    required this.result,
    super.key,
  });

  final RunningCountExerciseResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool correct = result.userAnswer == result.expectedCount;
    return Scaffold(
      appBar: AppBar(title: const Text('Correction détaillée')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            InfoCard(
              title: correct ? 'Bonne réponse' : 'Réponse à corriger',
              child: Text(
                'Tu as répondu ${result.userAnswer}. Le running count final attendu était ${result.expectedCount}.',
              ),
            ),
            const SizedBox(height: 16),
            ...List<Widget>.generate(result.cards.length, (int index) {
              final PlayingCard card = result.cards[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: SizedBox(width: 48, child: Center(child: Text(card.code))),
                title: Text('Carte ${index + 1}'),
                subtitle: Text('Cumul: ${result.cumulativeCounts[index]}'),
              );
            }),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final SessionResult session = SessionResult(
                  id: 'running-${DateTime.now().millisecondsSinceEpoch}',
                  type: SessionType.runningCount,
                  startedAt: DateTime.now().subtract(result.duration),
                  endedAt: DateTime.now(),
                  correctAnswers: correct ? 1 : 0,
                  totalAnswers: 1,
                  averageResponseMs: result.duration.inMilliseconds.toDouble(),
                  score: correct ? 120 : 40,
                  bestCombo: correct ? 1 : 0,
                  xpEarned: correct ? 30 : 10,
                  errorsByCard: correct ? const <String, int>{} : <String, int>{'sequence': 1},
                  metadata: <String, dynamic>{'expected': result.expectedCount, 'answer': result.userAnswer},
                );
                await ref.read(userStatsProvider.notifier).recordSession(session);
                if (context.mounted) {
                  await context.push('/session-result', extra: session);
                }
              },
              child: const Text('Enregistrer la session'),
            ),
          ],
        ),
      ),
    );
  }
}
