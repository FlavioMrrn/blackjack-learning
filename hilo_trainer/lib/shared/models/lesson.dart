class LessonQuizQuestion {
  const LessonQuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationMinutes,
    required this.sections,
    required this.takeaways,
    required this.quiz,
  });

  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final List<String> sections;
  final List<String> takeaways;
  final List<LessonQuizQuestion> quiz;
}
