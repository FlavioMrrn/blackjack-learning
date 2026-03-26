import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/widgets/info_card.dart';

class LearnIndexScreen extends ConsumerWidget {
  const LearnIndexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Lesson> lessons = ref.watch(lessonsProvider);
    final Map<String, LessonCompletion> progress =
        ref.watch(lessonProgressProvider).valueOrNull ?? <String, LessonCompletion>{};
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemBuilder: (BuildContext context, int index) {
        final Lesson lesson = lessons[index];
        final LessonCompletion? completion = progress[lesson.id];
        return InfoCard(
          title: lesson.title,
          trailing: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Chip(label: Text(lesson.levelLabel)),
              Chip(label: Text('${lesson.durationMinutes} min')),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(lesson.subtitle),
              const SizedBox(height: 12),
              if (completion != null)
                _LessonStatusBanner(
                  text: completion.isValidated
                      ? 'Leçon validée • ${completion.bestScore}/${completion.questionCount}'
                      : 'Quiz tenté • meilleur score ${completion.bestScore}/${completion.questionCount}',
                  icon: completion.isValidated ? Icons.verified_outlined : Icons.school_outlined,
                ),
              if (completion != null) const SizedBox(height: 12),
              Text(
                lesson.objectives.join(' • '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => context.push('/learn/${lesson.id}'),
                child: const Text('Ouvrir la leçon'),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 16),
      itemCount: lessons.length,
    );
  }
}

class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({
    required this.lessonId,
    super.key,
  });

  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Lesson? lesson = ref.read(lessonRepositoryProvider).findById(lessonId);
    if (lesson == null) {
      return const Scaffold(body: Center(child: Text('Leçon introuvable')));
    }
    final LessonCompletion? completion = ref.watch(lessonProgressProvider).valueOrNull?[lessonId];
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(lesson.subtitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            InfoCard(
              title: 'Objectifs',
              trailing: Chip(label: Text(lesson.levelLabel)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lesson.objectives
                    .map(
                      (String item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $item'),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (completion != null) ...<Widget>[
              _LessonStatusBanner(
                text: completion.isValidated
                    ? 'Leçon validée localement • meilleur score ${completion.bestScore}/${completion.questionCount}'
                    : 'Quiz déjà lancé • meilleur score ${completion.bestScore}/${completion.questionCount}',
                icon: completion.isValidated ? Icons.emoji_events_outlined : Icons.refresh_outlined,
              ),
              const SizedBox(height: 16),
            ],
            ...lesson.blocks.map(
              (LessonBlock block) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _LessonBlockCard(block: block),
              ),
            ),
            InfoCard(
              title: 'À retenir',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lesson.takeaways
                    .map(
                      (String take) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $take'),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                final Object? result = await context.push('/learn/$lessonId/quiz');
                if (!context.mounted || result is! LessonQuizResult) {
                  return;
                }
                final String message = result.isValidated
                    ? 'Bravo ! ${result.score}/${result.questionCount} • Leçon validée'
                    : 'Quiz terminé avec succès • ${result.score}/${result.questionCount}';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text(message),
                  ),
                );
              },
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Lancer le quiz de validation'),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonQuizScreen extends ConsumerStatefulWidget {
  const LessonQuizScreen({
    required this.lessonId,
    super.key,
  });

  final String lessonId;

  @override
  ConsumerState<LessonQuizScreen> createState() => _LessonQuizScreenState();
}

class _LessonQuizScreenState extends ConsumerState<LessonQuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _submitted = false;
  bool _isSaving = false;
  String? _inlineFeedback;

  @override
  Widget build(BuildContext context) {
    final Lesson? lesson = ref.read(lessonRepositoryProvider).findById(widget.lessonId);
    if (lesson == null) {
      return const Scaffold(body: Center(child: Text('Quiz introuvable')));
    }
    final LessonQuizQuestion question = lesson.quiz[_index];
    final bool isLastQuestion = _index == lesson.quiz.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text('Quiz • ${lesson.title}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Question ${_index + 1} sur ${lesson.quiz.length}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (_index + 1) / lesson.quiz.length,
                minHeight: 10,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 20),
              Text(question.prompt, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ...List<Widget>.generate(question.options.length, (int index) {
                final bool isSelected = _selected == index;
                final bool isCorrect = _submitted && index == question.correctIndex;
                final bool isWrongSelection = _submitted && isSelected && !isCorrect;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: isCorrect
                          ? Theme.of(context).colorScheme.primaryContainer
                          : isWrongSelection
                              ? Theme.of(context).colorScheme.errorContainer
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                    child: RadioListTile<int>(
                      value: index,
                      groupValue: _selected,
                      onChanged: _submitted ? null : (int? value) => setState(() => _selected = value),
                      title: Text(question.options[index]),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              if (_inlineFeedback != null)
                _LessonStatusBanner(
                  text: _inlineFeedback!,
                  icon: _submitted && _selected == question.correctIndex
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
                ),
              const Spacer(),
              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : !_submitted
                        ? (_selected == null ? null : () => _submitAnswer(question))
                        : () => _advanceOrFinish(lesson, isLastQuestion),
                child: Text(
                  !_submitted
                      ? 'Valider'
                      : isLastQuestion
                          ? 'Voir le résultat'
                          : 'Question suivante',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitAnswer(LessonQuizQuestion question) {
    final bool correct = _selected == question.correctIndex;
    setState(() {
      if (correct) {
        _score += 1;
      }
      _submitted = true;
      _inlineFeedback = correct
          ? 'Bonne réponse. ${question.explanation}'
          : 'Réponse sous-optimale. ${question.explanation}';
    });
  }

  Future<void> _advanceOrFinish(Lesson lesson, bool isLastQuestion) async {
    if (!isLastQuestion) {
      setState(() {
        _index += 1;
        _selected = null;
        _submitted = false;
        _inlineFeedback = null;
      });
      return;
    }
    setState(() => _isSaving = true);
    final LessonQuizResult result = await _saveResult(lesson);
    if (!mounted) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Quiz terminé', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                result.isValidated
                    ? 'Bravo ! ${result.score}/${result.questionCount} • Leçon validée'
                    : 'Score final : ${result.score}/${result.questionCount}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Text(
                result.isValidated
                    ? 'Le quiz est enregistré localement comme validé. Tu peux revenir plus tard pour améliorer encore la fluidité.'
                    : 'Le quiz est enregistré localement. Relance-le quand tu veux pour consolider la leçon.',
              ),
            ],
          ),
        );
      },
    );
    if (!mounted) {
      return;
    }
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (mounted) {
          context.pop(result);
        }
      }),
    );
  }

  Future<LessonQuizResult> _saveResult(Lesson lesson) async {
    final LessonCompletion completion =
        await ref.read(lessonProgressProvider.notifier).saveQuizResult(
              lessonId: widget.lessonId,
              score: _score,
              questionCount: lesson.quiz.length,
            );
    return LessonQuizResult(
      lessonId: widget.lessonId,
      score: _score,
      questionCount: lesson.quiz.length,
      isValidated: completion.isValidated,
    );
  }
}

class LessonQuizResult {
  const LessonQuizResult({
    required this.lessonId,
    required this.score,
    required this.questionCount,
    required this.isValidated,
  });

  final String lessonId;
  final int score;
  final int questionCount;
  final bool isValidated;
}

class _LessonBlockCard extends StatelessWidget {
  const _LessonBlockCard({required this.block});

  final LessonBlock block;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ({Color background, Color accent, IconData icon}) style = switch (block.type) {
      LessonBlockType.paragraph => (
          background: scheme.surface,
          accent: scheme.primary,
          icon: Icons.article_outlined,
        ),
      LessonBlockType.example => (
          background: scheme.secondaryContainer,
          accent: scheme.secondary,
          icon: Icons.lightbulb_outline,
        ),
      LessonBlockType.highlight => (
          background: scheme.primaryContainer,
          accent: scheme.primary,
          icon: Icons.push_pin_outlined,
        ),
      LessonBlockType.warning => (
          background: scheme.errorContainer,
          accent: scheme.error,
          icon: Icons.warning_amber_outlined,
        ),
      LessonBlockType.challenge => (
          background: scheme.tertiaryContainer,
          accent: scheme.tertiary,
          icon: Icons.psychology_outlined,
        ),
    };
    return Container(
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: style.accent.withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(style.icon, color: style.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  block.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(block.body),
          if (block.bullets.isNotEmpty) const SizedBox(height: 12),
          ...block.bullets.map(
            (String bullet) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('• $bullet'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonStatusBanner extends StatelessWidget {
  const _LessonStatusBanner({
    required this.text,
    required this.icon,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
