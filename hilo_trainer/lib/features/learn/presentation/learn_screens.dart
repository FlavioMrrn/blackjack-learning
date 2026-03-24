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
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemBuilder: (BuildContext context, int index) {
        final Lesson lesson = lessons[index];
        return InfoCard(
          title: lesson.title,
          trailing: Chip(label: Text('${lesson.durationMinutes} min')),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(lesson.subtitle),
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
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text(lesson.subtitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ...lesson.sections.map(
              (String section) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(section),
              ),
            ),
            const SizedBox(height: 8),
            InfoCard(
              title: 'À retenir',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: lesson.takeaways
                    .map((String take) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text('• $take'),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.push('/learn/$lessonId/quiz'),
              child: const Text('Lancer le quiz de validation'),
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

  @override
  Widget build(BuildContext context) {
    final Lesson? lesson = ref.read(lessonRepositoryProvider).findById(widget.lessonId);
    if (lesson == null) {
      return const Scaffold(body: Center(child: Text('Quiz introuvable')));
    }
    final LessonQuizQuestion question = lesson.quiz[_index];
    return Scaffold(
      appBar: AppBar(title: Text('Quiz • ${lesson.title}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinearProgressIndicator(value: (_index + 1) / lesson.quiz.length),
              const SizedBox(height: 20),
              Text(question.prompt, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ...List<Widget>.generate(question.options.length, (int index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ChoiceChip(
                    label: Text(question.options[index]),
                    selected: _selected == index,
                    onSelected: (_) => setState(() => _selected = index),
                  ),
                );
              }),
              const Spacer(),
              ElevatedButton(
                onPressed: _selected == null
                    ? null
                    : () {
                        final bool correct = _selected == question.correctIndex;
                        if (correct) {
                          _score += 1;
                        }
                        if (_index == lesson.quiz.length - 1) {
                          showDialog<void>(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text('Score: $_score / ${lesson.quiz.length}'),
                                content: Text(question.explanation),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => context.pop(),
                                    child: const Text('Fermer'),
                                  ),
                                ],
                              );
                            },
                          );
                        } else {
                          setState(() {
                            _index += 1;
                            _selected = null;
                          });
                        }
                      },
                child: const Text('Valider'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
