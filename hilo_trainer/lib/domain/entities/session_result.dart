enum SessionType {
  flashCards,
  runningCount,
  trueCount,
  shoeSimulator,
  blackjackCoach,
}

class SessionResult {
  const SessionResult({
    required this.id,
    required this.type,
    required this.startedAt,
    required this.endedAt,
    required this.correctAnswers,
    required this.totalAnswers,
    required this.averageResponseMs,
    required this.score,
    required this.bestCombo,
    required this.xpEarned,
    required this.errorsByCard,
    this.metadata = const <String, dynamic>{},
  });

  final String id;
  final SessionType type;
  final DateTime startedAt;
  final DateTime endedAt;
  final int correctAnswers;
  final int totalAnswers;
  final double averageResponseMs;
  final int score;
  final int bestCombo;
  final int xpEarned;
  final Map<String, int> errorsByCard;
  final Map<String, dynamic> metadata;

  double get accuracy => totalAnswers == 0 ? 0 : correctAnswers / totalAnswers;
  Duration get duration => endedAt.difference(startedAt);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt.toIso8601String(),
      'correctAnswers': correctAnswers,
      'totalAnswers': totalAnswers,
      'averageResponseMs': averageResponseMs,
      'score': score,
      'bestCombo': bestCombo,
      'xpEarned': xpEarned,
      'errorsByCard': errorsByCard,
      'metadata': metadata,
    };
  }

  factory SessionResult.fromMap(Map<dynamic, dynamic> map) {
    return SessionResult(
      id: map['id'] as String,
      type: SessionType.values.firstWhere(
        (SessionType entry) => entry.name == map['type'],
      ),
      startedAt: DateTime.parse(map['startedAt'] as String),
      endedAt: DateTime.parse(map['endedAt'] as String),
      correctAnswers: map['correctAnswers'] as int,
      totalAnswers: map['totalAnswers'] as int,
      averageResponseMs: (map['averageResponseMs'] as num).toDouble(),
      score: map['score'] as int,
      bestCombo: map['bestCombo'] as int,
      xpEarned: map['xpEarned'] as int,
      errorsByCard: Map<String, int>.from(map['errorsByCard'] as Map),
      metadata: Map<String, dynamic>.from(map['metadata'] as Map? ?? <String, dynamic>{}),
    );
  }
}
