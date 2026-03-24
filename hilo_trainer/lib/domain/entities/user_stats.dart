import '../../core/constants/app_constants.dart';
import 'session_result.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

enum AppLanguage {
  fr,
  en,
}

enum ExperienceMode {
  beginner,
  expert,
}

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.language = AppLanguage.fr,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.animationSpeed = 1,
    this.showTips = true,
    this.onboardingSeen = false,
    this.disclaimerAccepted = false,
    this.experienceMode = ExperienceMode.beginner,
  });

  final AppThemeMode themeMode;
  final AppLanguage language;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final double animationSpeed;
  final bool showTips;
  final bool onboardingSeen;
  final bool disclaimerAccepted;
  final ExperienceMode experienceMode;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLanguage? language,
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? animationSpeed,
    bool? showTips,
    bool? onboardingSeen,
    bool? disclaimerAccepted,
    ExperienceMode? experienceMode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      showTips: showTips ?? this.showTips,
      onboardingSeen: onboardingSeen ?? this.onboardingSeen,
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      experienceMode: experienceMode ?? this.experienceMode,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'themeMode': themeMode.name,
      'language': language.name,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'animationSpeed': animationSpeed,
      'showTips': showTips,
      'onboardingSeen': onboardingSeen,
      'disclaimerAccepted': disclaimerAccepted,
      'experienceMode': experienceMode.name,
    };
  }

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) {
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (AppThemeMode entry) => entry.name == map['themeMode'],
        orElse: () => AppThemeMode.system,
      ),
      language: AppLanguage.values.firstWhere(
        (AppLanguage entry) => entry.name == map['language'],
        orElse: () => AppLanguage.fr,
      ),
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      vibrationEnabled: map['vibrationEnabled'] as bool? ?? true,
      animationSpeed: (map['animationSpeed'] as num?)?.toDouble() ?? 1,
      showTips: map['showTips'] as bool? ?? true,
      onboardingSeen: map['onboardingSeen'] as bool? ?? false,
      disclaimerAccepted: map['disclaimerAccepted'] as bool? ?? false,
      experienceMode: ExperienceMode.values.firstWhere(
        (ExperienceMode entry) => entry.name == map['experienceMode'],
        orElse: () => ExperienceMode.beginner,
      ),
    );
  }
}

class DailyProgressPoint {
  const DailyProgressPoint({
    required this.date,
    required this.accuracy,
    required this.xp,
  });

  final DateTime date;
  final double accuracy;
  final int xp;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'date': date.toIso8601String(),
      'accuracy': accuracy,
      'xp': xp,
    };
  }

  factory DailyProgressPoint.fromMap(Map<dynamic, dynamic> map) {
    return DailyProgressPoint(
      date: DateTime.parse(map['date'] as String),
      accuracy: (map['accuracy'] as num).toDouble(),
      xp: map['xp'] as int,
    );
  }
}

class UserStats {
  const UserStats({
    required this.totalSessions,
    required this.totalTrainingSeconds,
    required this.totalCorrectAnswers,
    required this.totalAnswers,
    required this.averageResponseMs,
    required this.bestCombo,
    required this.highScore,
    required this.xp,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastTrainingAt,
    required this.modeAccuracy,
    required this.cardMistakes,
    required this.dailyProgress,
    required this.sessions,
  });

  factory UserStats.initial() {
    return const UserStats(
      totalSessions: 0,
      totalTrainingSeconds: 0,
      totalCorrectAnswers: 0,
      totalAnswers: 0,
      averageResponseMs: 0,
      bestCombo: 0,
      highScore: 0,
      xp: 0,
      currentStreak: 0,
      longestStreak: 0,
      lastTrainingAt: null,
      modeAccuracy: <String, double>{},
      cardMistakes: <String, int>{},
      dailyProgress: <DailyProgressPoint>[],
      sessions: <SessionResult>[],
    );
  }

  final int totalSessions;
  final int totalTrainingSeconds;
  final int totalCorrectAnswers;
  final int totalAnswers;
  final double averageResponseMs;
  final int bestCombo;
  final int highScore;
  final int xp;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastTrainingAt;
  final Map<String, double> modeAccuracy;
  final Map<String, int> cardMistakes;
  final List<DailyProgressPoint> dailyProgress;
  final List<SessionResult> sessions;

  double get globalAccuracy => totalAnswers == 0 ? 0 : totalCorrectAnswers / totalAnswers;
  int get level => (xp ~/ AppConstants.levelXpStep) + 1;
  int get xpToNextLevel => AppConstants.levelXpStep - (xp % AppConstants.levelXpStep);

  UserStats addSession(SessionResult session) {
    final int updatedAnswers = totalAnswers + session.totalAnswers;
    final int updatedCorrect = totalCorrectAnswers + session.correctAnswers;
    final double nextAverage = totalSessions == 0
        ? session.averageResponseMs
        : ((averageResponseMs * totalSessions) + session.averageResponseMs) /
            (totalSessions + 1);
    final Map<String, double> updatedModes = Map<String, double>.from(modeAccuracy)
      ..[session.type.name] = session.accuracy;
    final Map<String, int> updatedMistakes = Map<String, int>.from(cardMistakes);
    session.errorsByCard.forEach((String key, int value) {
      updatedMistakes[key] = (updatedMistakes[key] ?? 0) + value;
    });
    final DateTime day = DateTime(
      session.endedAt.year,
      session.endedAt.month,
      session.endedAt.day,
    );
    final List<DailyProgressPoint> progress = List<DailyProgressPoint>.from(dailyProgress);
    final int existingIndex = progress.indexWhere(
      (DailyProgressPoint entry) =>
          entry.date.year == day.year &&
          entry.date.month == day.month &&
          entry.date.day == day.day,
    );
    final DailyProgressPoint point = DailyProgressPoint(
      date: day,
      accuracy: session.accuracy,
      xp: session.xpEarned,
    );
    if (existingIndex == -1) {
      progress.add(point);
    } else {
      progress[existingIndex] = DailyProgressPoint(
        date: day,
        accuracy: (progress[existingIndex].accuracy + session.accuracy) / 2,
        xp: progress[existingIndex].xp + session.xpEarned,
      );
    }
    final int streak = _calculateStreak(
      lastTrainingAt: lastTrainingAt,
      currentStreak: currentStreak,
      sessionDate: day,
    );
    return UserStats(
      totalSessions: totalSessions + 1,
      totalTrainingSeconds: totalTrainingSeconds + session.duration.inSeconds,
      totalCorrectAnswers: updatedCorrect,
      totalAnswers: updatedAnswers,
      averageResponseMs: nextAverage,
      bestCombo: session.bestCombo > bestCombo ? session.bestCombo : bestCombo,
      highScore: session.score > highScore ? session.score : highScore,
      xp: xp + session.xpEarned,
      currentStreak: streak,
      longestStreak: streak > longestStreak ? streak : longestStreak,
      lastTrainingAt: session.endedAt,
      modeAccuracy: updatedModes,
      cardMistakes: updatedMistakes,
      dailyProgress: progress,
      sessions: <SessionResult>[session, ...sessions].take(30).toList(),
    );
  }

  static int _calculateStreak({
    required DateTime? lastTrainingAt,
    required int currentStreak,
    required DateTime sessionDate,
  }) {
    if (lastTrainingAt == null) {
      return 1;
    }
    final DateTime previous = DateTime(
      lastTrainingAt.year,
      lastTrainingAt.month,
      lastTrainingAt.day,
    );
    final int delta = sessionDate.difference(previous).inDays;
    if (delta == 0) {
      return currentStreak == 0 ? 1 : currentStreak;
    }
    if (delta == 1) {
      return currentStreak + 1;
    }
    return 1;
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'totalSessions': totalSessions,
      'totalTrainingSeconds': totalTrainingSeconds,
      'totalCorrectAnswers': totalCorrectAnswers,
      'totalAnswers': totalAnswers,
      'averageResponseMs': averageResponseMs,
      'bestCombo': bestCombo,
      'highScore': highScore,
      'xp': xp,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastTrainingAt': lastTrainingAt?.toIso8601String(),
      'modeAccuracy': modeAccuracy,
      'cardMistakes': cardMistakes,
      'dailyProgress': dailyProgress.map((DailyProgressPoint entry) => entry.toMap()).toList(),
      'sessions': sessions.map((SessionResult session) => session.toMap()).toList(),
    };
  }

  factory UserStats.fromMap(Map<dynamic, dynamic> map) {
    return UserStats(
      totalSessions: map['totalSessions'] as int? ?? 0,
      totalTrainingSeconds: map['totalTrainingSeconds'] as int? ?? 0,
      totalCorrectAnswers: map['totalCorrectAnswers'] as int? ?? 0,
      totalAnswers: map['totalAnswers'] as int? ?? 0,
      averageResponseMs: (map['averageResponseMs'] as num?)?.toDouble() ?? 0,
      bestCombo: map['bestCombo'] as int? ?? 0,
      highScore: map['highScore'] as int? ?? 0,
      xp: map['xp'] as int? ?? 0,
      currentStreak: map['currentStreak'] as int? ?? 0,
      longestStreak: map['longestStreak'] as int? ?? 0,
      lastTrainingAt: map['lastTrainingAt'] == null
          ? null
          : DateTime.parse(map['lastTrainingAt'] as String),
      modeAccuracy: Map<String, double>.from(
        (map['modeAccuracy'] as Map? ?? <String, double>{}).map(
          (Object? key, Object? value) => MapEntry(
            key as String,
            (value as num).toDouble(),
          ),
        ),
      ),
      cardMistakes: Map<String, int>.from(map['cardMistakes'] as Map? ?? <String, int>{}),
      dailyProgress: ((map['dailyProgress'] as List?) ?? <dynamic>[])
          .map((dynamic entry) => DailyProgressPoint.fromMap(entry as Map))
          .toList(),
      sessions: ((map['sessions'] as List?) ?? <dynamic>[])
          .map((dynamic entry) => SessionResult.fromMap(entry as Map))
          .toList(),
    );
  }
}
