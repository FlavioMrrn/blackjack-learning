import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../domain/entities/card.dart';
import '../../../domain/entities/session_result.dart';
import '../../../shared/models/drill_models.dart';
import '../../../shared/widgets/card_widget.dart';
import '../../../shared/widgets/info_card.dart';

class ShoeSimulatorSetupScreen extends StatefulWidget {
  const ShoeSimulatorSetupScreen({super.key});

  @override
  State<ShoeSimulatorSetupScreen> createState() => _ShoeSimulatorSetupScreenState();
}

class _ShoeSimulatorSetupScreenState extends State<ShoeSimulatorSetupScreen> {
  int _decks = 6;
  double _penetration = 0.75;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        InfoCard(
          title: 'Simulation de chaussure',
          child: Column(
            children: <Widget>[
              DropdownButtonFormField<int>(
                value: _decks,
                decoration: const InputDecoration(labelText: 'Nombre de jeux'),
                items: const <DropdownMenuItem<int>>[
                  DropdownMenuItem(value: 1, child: Text('1 deck')),
                  DropdownMenuItem(value: 2, child: Text('2 decks')),
                  DropdownMenuItem(value: 4, child: Text('4 decks')),
                  DropdownMenuItem(value: 6, child: Text('6 decks')),
                  DropdownMenuItem(value: 8, child: Text('8 decks')),
                ],
                onChanged: (int? value) => setState(() => _decks = value ?? 6),
              ),
              const SizedBox(height: 12),
              Slider(
                value: _penetration,
                min: 0.5,
                max: 0.9,
                divisions: 4,
                label: '${(_penetration * 100).round()} %',
                onChanged: (double value) => setState(() => _penetration = value),
              ),
              Text('Pénétration: ${(_penetration * 100).round()} %'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push(
                  '/shoe/play',
                  extra: ShoeSimulatorConfig(deckCount: _decks, penetration: _penetration),
                ),
                child: const Text('Lancer la simulation'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ShoeSimulatorPlayScreen extends ConsumerStatefulWidget {
  const ShoeSimulatorPlayScreen({
    required this.config,
    super.key,
  });

  final ShoeSimulatorConfig config;

  @override
  ConsumerState<ShoeSimulatorPlayScreen> createState() => _ShoeSimulatorPlayScreenState();
}

class _ShoeSimulatorPlayScreenState extends ConsumerState<ShoeSimulatorPlayScreen> {
  late final List<PlayingCard> _shoe;
  final TextEditingController _runningController = TextEditingController();
  final TextEditingController _trueController = TextEditingController();
  int _index = 0;
  int _runningCount = 0;
  int _checks = 0;
  int _correctChecks = 0;
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _shoe = ref.read(shoeGeneratorProvider).generate(
          deckCount: widget.config.deckCount,
          seed: Random().nextInt(99999),
        );
    _startedAt = DateTime.now();
  }

  @override
  void dispose() {
    _runningController.dispose();
    _trueController.dispose();
    super.dispose();
  }

  int get _maxCards => (_shoe.length * widget.config.penetration).floor();

  Future<void> _finish() async {
    final SessionResult result = SessionResult(
      id: 'shoe-${DateTime.now().millisecondsSinceEpoch}',
      type: SessionType.shoeSimulator,
      startedAt: _startedAt,
      endedAt: DateTime.now(),
      correctAnswers: _correctChecks,
      totalAnswers: _checks == 0 ? 1 : _checks,
      averageResponseMs:
          DateTime.now().difference(_startedAt).inMilliseconds / (_checks == 0 ? 1 : _checks),
      score: _correctChecks * 50,
      bestCombo: _correctChecks,
      xpEarned: 30 + (_correctChecks * 12),
      errorsByCard: <String, int>{'estimation': (_checks - _correctChecks).clamp(0, 999)},
      metadata: <String, dynamic>{
        'deckCount': widget.config.deckCount,
        'penetration': widget.config.penetration,
      },
    );
    await ref.read(userStatsProvider.notifier).recordSession(result);
    if (mounted) {
      await context.push('/session-result', extra: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final PlayingCard? current = _index == 0 ? null : _shoe[_index - 1];
    final double decksRemaining = ref.read(trueCountCalculatorProvider).decksRemaining(
          cardsRemaining: (_shoe.length - _index).clamp(0, _shoe.length),
        );
    final int trueCount = ref.read(trueCountCalculatorProvider).calculate(
          runningCount: _runningCount,
          decksRemaining: decksRemaining,
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Simulation de chaussure')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text('Cartes vues: $_index / $_maxCards'),
            const SizedBox(height: 12),
            if (current != null) Center(child: PlayingCardWidget(card: current)),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: ElevatedButton(
                    onPressed: _index >= _maxCards
                        ? null
                        : () {
                            final PlayingCard next = _shoe[_index];
                            setState(() {
                              _runningCount += ref.read(hiLoValueResolverProvider).resolve(next);
                              _index += 1;
                            });
                          },
                    child: const Text('Carte suivante'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _finish,
                    child: const Text('Terminer'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            InfoCard(
              title: 'Estimation joueur',
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _runningController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Running count estimé'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _trueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'True count estimé'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      final int runningGuess = int.tryParse(_runningController.text) ?? 0;
                      final int trueGuess = int.tryParse(_trueController.text) ?? 0;
                      setState(() {
                        _checks += 2;
                        if (runningGuess == _runningCount) {
                          _correctChecks += 1;
                        }
                        if (trueGuess == trueCount) {
                          _correctChecks += 1;
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Référence: RC $_runningCount • TC $trueCount')),
                      );
                    },
                    child: const Text('Valider mon estimation'),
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
