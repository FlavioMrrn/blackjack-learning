import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../domain/entities/session_result.dart';
import '../../../../domain/usecases/hi_lo_engine.dart';
import '../../../../shared/models/drill_models.dart';
import '../../../../shared/widgets/info_card.dart';

class TrueCountSetupScreen extends StatefulWidget {
  const TrueCountSetupScreen({super.key});

  @override
  State<TrueCountSetupScreen> createState() => _TrueCountSetupScreenState();
}

class _TrueCountSetupScreenState extends State<TrueCountSetupScreen> {
  int _rounds = 5;
  bool _multipleChoice = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup true count')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: InfoCard(
            title: 'Convention utilisée',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('True Count = Running Count / Decks Restants'),
                const SizedBox(height: 8),
                const Text('Arrondi appliqué partout: vers zéro via truncate().'),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _rounds,
                  decoration: const InputDecoration(labelText: 'Nombre de questions'),
                  items: const <DropdownMenuItem<int>>[
                    DropdownMenuItem(value: 5, child: Text('5 questions')),
                    DropdownMenuItem(value: 10, child: Text('10 questions')),
                  ],
                  onChanged: (int? value) => setState(() => _rounds = value ?? 5),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mode QCM'),
                  value: _multipleChoice,
                  onChanged: (bool value) => setState(() => _multipleChoice = value),
                ),
                ElevatedButton(
                  onPressed: () => context.push(
                    '/training/true/play',
                    extra: TrueCountConfig(rounds: _rounds, multipleChoice: _multipleChoice),
                  ),
                  child: const Text('Commencer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TrueCountPlayScreen extends ConsumerStatefulWidget {
  const TrueCountPlayScreen({
    required this.config,
    super.key,
  });

  final TrueCountConfig config;

  @override
  ConsumerState<TrueCountPlayScreen> createState() => _TrueCountPlayScreenState();
}

class _TrueCountPlayScreenState extends ConsumerState<TrueCountPlayScreen> {
  late final List<TrueCountQuestion> _questions;
  int _index = 0;
  int _correct = 0;
  final TextEditingController _controller = TextEditingController();
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    final Random random = Random();
    final TrueCountCalculator calculator = ref.read(trueCountCalculatorProvider);
    _questions = List<TrueCountQuestion>.generate(widget.config.rounds, (_) {
      final int runningCount = random.nextInt(15) - 7;
      final double decksRemaining = (random.nextInt(7) + 1) / 2;
      final int answer = calculator.calculate(
        runningCount: runningCount,
        decksRemaining: decksRemaining,
      );
      return TrueCountQuestion(
        runningCount: runningCount,
        decksRemaining: decksRemaining,
        correctAnswer: answer,
        options: <int>[answer - 1, answer, answer + 1]..shuffle(random),
      );
    });
    _startedAt = DateTime.now();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(int value) async {
    if (value == _questions[_index].correctAnswer) {
      _correct += 1;
    }
    if (_index == _questions.length - 1) {
      final SessionResult result = SessionResult(
        id: 'true-${DateTime.now().millisecondsSinceEpoch}',
        type: SessionType.trueCount,
        startedAt: _startedAt,
        endedAt: DateTime.now(),
        correctAnswers: _correct,
        totalAnswers: _questions.length,
        averageResponseMs:
            DateTime.now().difference(_startedAt).inMilliseconds / _questions.length,
        score: _correct * 25,
        bestCombo: _correct,
        xpEarned: _correct * 8,
        errorsByCard: <String, int>{'true_count': _questions.length - _correct},
        metadata: const <String, dynamic>{'rounding': 'toward_zero'},
      );
      await ref.read(userStatsProvider.notifier).recordSession(result);
      if (mounted) {
        await context.push('/session-result', extra: result);
      }
      return;
    }
    setState(() {
      _index += 1;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TrueCountQuestion question = _questions[_index];
    return Scaffold(
      appBar: AppBar(title: const Text('Drill true count')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinearProgressIndicator(value: (_index + 1) / _questions.length),
              const SizedBox(height: 20),
              InfoCard(
                title: 'Question ${_index + 1}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Running count: ${question.runningCount >= 0 ? '+' : ''}${question.runningCount}'),
                    const SizedBox(height: 8),
                    Text('Decks restants: ${question.decksRemaining.toStringAsFixed(1)}'),
                    const SizedBox(height: 8),
                    const Text('Rappel: l’application tronque vers zéro.'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (widget.config.multipleChoice)
                ...question.options.map(
                  (int option) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilledButton.tonal(
                      onPressed: () => _submit(option),
                      child: Text('$option'),
                    ),
                  ),
                )
              else ...<Widget>[
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Ta réponse'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _submit(int.tryParse(_controller.text) ?? 0),
                  child: const Text('Valider'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
