import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/app_providers.dart';
import '../../../../domain/entities/session_result.dart';
import '../../../../domain/entities/user_stats.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/info_card.dart';
import '../../../../shared/widgets/stat_tile.dart';

class FlashCardDrillScreen extends ConsumerStatefulWidget {
  const FlashCardDrillScreen({super.key});

  @override
  ConsumerState<FlashCardDrillScreen> createState() => _FlashCardDrillScreenState();
}

class _FlashCardDrillScreenState extends ConsumerState<FlashCardDrillScreen> {
  bool _timedMode = false;
  int _remainingSeconds = 60;
  Timer? _timer;
  DateTime? _questionStart;
  bool _started = false;
  bool _navigating = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _started = true;
      _remainingSeconds = 60;
    });
    ref.read(flashDrillControllerProvider.notifier).start();
    _questionStart = DateTime.now();
    _timer?.cancel();
    if (_timedMode) {
      _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_remainingSeconds <= 1) {
          timer.cancel();
          _finish();
          return;
        }
        setState(() => _remainingSeconds -= 1);
      });
    }
  }

  Future<void> _submit(int value) async {
    if (_questionStart == null) {
      return;
    }
    final Duration duration = DateTime.now().difference(_questionStart!);
    ref.read(flashDrillControllerProvider.notifier).answer(
          value,
          maxCards: _timedMode ? null : 20,
          responseTime: duration,
        );
    _questionStart = DateTime.now();
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) {
        ref.read(flashDrillControllerProvider.notifier).clearFeedback();
      }
    });
    final FlashDrillState state = ref.read(flashDrillControllerProvider);
    if (!_timedMode && state.completed) {
      await _finish();
    }
  }

  Future<void> _finish() async {
    if (_navigating || !_started) {
      return;
    }
    _navigating = true;
    _timer?.cancel();
    final SessionResult result =
        ref.read(flashDrillControllerProvider.notifier).buildResult();
    await ref.read(userStatsProvider.notifier).recordSession(result);
    if (mounted) {
      await context.push('/session-result', extra: result);
    }
    if (mounted) {
      setState(() {
        _started = false;
        _navigating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final FlashDrillState state = ref.watch(flashDrillControllerProvider);
    final AppSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final int hiLoValue = ref.read(hiLoValueResolverProvider).resolve(state.currentCard);
    return Scaffold(
      appBar: AppBar(title: const Text('Drill flash Hi-Lo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            if (!_started)
              InfoCard(
                title: 'Configurer la session',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mode chrono 60 secondes'),
                      value: _timedMode,
                      onChanged: (bool value) => setState(() => _timedMode = value),
                    ),
                    const Text('Sinon, la session s’arrête après 20 cartes.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _startSession,
                      child: const Text('Démarrer'),
                    ),
                  ],
                ),
              ),
            if (_started) ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: StatTile(label: 'Score', value: '${state.score}', icon: Icons.stars_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: StatTile(label: 'Combo', value: '${state.combo}', icon: Icons.local_fire_department_outlined)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: StatTile(
                      label: _timedMode ? 'Temps restant' : 'Cartes',
                      value: _timedMode ? '${_remainingSeconds}s' : '${state.total}/20',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Précision',
                      value: state.total == 0 ? '0 %' : '${((state.correct / state.total) * 100).toStringAsFixed(0)} %',
                      icon: Icons.gps_fixed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: AnimatedScale(
                  scale: state.showFeedback ? 1.02 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: PlayingCardWidget(
                    card: state.currentCard,
                    showValueHint: settings.experienceMode == ExperienceMode.beginner,
                    hiLoValue: hiLoValue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                settings.experienceMode == ExperienceMode.beginner
                    ? 'Rappel visuel activé en mode débutant.'
                    : 'Réponds sans aide visuelle.',
                textAlign: TextAlign.center,
              ),
              if (state.showFeedback && state.lastAnswerWasCorrect != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    state.lastAnswerWasCorrect! ? 'Correct' : 'Incorrect',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: state.lastAnswerWasCorrect! ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _submit(1),
                      child: const Text('+1'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => _submit(0),
                      child: const Text('0'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _submit(-1),
                      child: const Text('-1'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _finish,
                child: const Text('Terminer la session'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
