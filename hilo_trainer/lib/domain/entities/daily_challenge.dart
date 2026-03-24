enum DailyChallengeType {
  flash,
  runningCount,
  trueCount,
}

class DailyChallenge {
  const DailyChallenge({
    required this.date,
    required this.type,
    required this.title,
    required this.description,
    required this.targetScore,
    required this.seed,
    this.bestScore = 0,
    this.completed = false,
  });

  final DateTime date;
  final DailyChallengeType type;
  final String title;
  final String description;
  final int targetScore;
  final int seed;
  final int bestScore;
  final bool completed;

  DailyChallenge copyWith({
    DateTime? date,
    DailyChallengeType? type,
    String? title,
    String? description,
    int? targetScore,
    int? seed,
    int? bestScore,
    bool? completed,
  }) {
    return DailyChallenge(
      date: date ?? this.date,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      targetScore: targetScore ?? this.targetScore,
      seed: seed ?? this.seed,
      bestScore: bestScore ?? this.bestScore,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'date': date.toIso8601String(),
      'type': type.name,
      'title': title,
      'description': description,
      'targetScore': targetScore,
      'seed': seed,
      'bestScore': bestScore,
      'completed': completed,
    };
  }

  factory DailyChallenge.fromMap(Map<dynamic, dynamic> map) {
    return DailyChallenge(
      date: DateTime.parse(map['date'] as String),
      type: DailyChallengeType.values.firstWhere(
        (DailyChallengeType entry) => entry.name == map['type'],
      ),
      title: map['title'] as String,
      description: map['description'] as String,
      targetScore: map['targetScore'] as int,
      seed: map['seed'] as int,
      bestScore: map['bestScore'] as int? ?? 0,
      completed: map['completed'] as bool? ?? false,
    );
  }
}
