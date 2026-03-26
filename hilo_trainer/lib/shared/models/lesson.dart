enum LessonBlockType {
  paragraph,
  example,
  highlight,
  warning,
  challenge,
}

class LessonBlock {
  const LessonBlock({
    required this.type,
    required this.title,
    required this.body,
    this.bullets = const <String>[],
  });

  final LessonBlockType type;
  final String title;
  final String body;
  final List<String> bullets;
}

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
    required this.levelLabel,
    required this.objectives,
    required this.blocks,
    required this.takeaways,
    required this.quiz,
  });

  final String id;
  final String title;
  final String subtitle;
  final int durationMinutes;
  final String levelLabel;
  final List<String> objectives;
  final List<LessonBlock> blocks;
  final List<String> takeaways;
  final List<LessonQuizQuestion> quiz;
}

class LessonCompletion {
  const LessonCompletion({
    required this.lessonId,
    required this.bestScore,
    required this.questionCount,
    required this.completedAt,
    required this.isValidated,
  });

  final String lessonId;
  final int bestScore;
  final int questionCount;
  final DateTime completedAt;
  final bool isValidated;

  LessonCompletion copyWith({
    String? lessonId,
    int? bestScore,
    int? questionCount,
    DateTime? completedAt,
    bool? isValidated,
  }) {
    return LessonCompletion(
      lessonId: lessonId ?? this.lessonId,
      bestScore: bestScore ?? this.bestScore,
      questionCount: questionCount ?? this.questionCount,
      completedAt: completedAt ?? this.completedAt,
      isValidated: isValidated ?? this.isValidated,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'lessonId': lessonId,
      'bestScore': bestScore,
      'questionCount': questionCount,
      'completedAt': completedAt.toIso8601String(),
      'isValidated': isValidated,
    };
  }

  factory LessonCompletion.fromMap(Map<dynamic, dynamic> map) {
    return LessonCompletion(
      lessonId: map['lessonId'] as String,
      bestScore: map['bestScore'] as int? ?? 0,
      questionCount: map['questionCount'] as int? ?? 0,
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ?? DateTime.now(),
      isValidated: map['isValidated'] as bool? ?? false,
    );
  }
}
