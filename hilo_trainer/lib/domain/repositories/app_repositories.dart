import '../entities/achievement.dart';
import '../entities/daily_challenge.dart';
import '../entities/user_stats.dart';
import '../../shared/models/lesson.dart';

abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

abstract class StatsRepository {
  Future<UserStats> load();
  Future<void> save(UserStats stats);
}

abstract class AchievementRepository {
  Future<List<Achievement>> load();
  Future<void> save(List<Achievement> achievements);
}

abstract class ChallengeRepository {
  Future<DailyChallenge?> load();
  Future<void> save(DailyChallenge challenge);
}

abstract class LessonRepository {
  List<Lesson> fetchLessons();
  Lesson? findById(String id);
}

abstract class LessonProgressRepository {
  Future<Map<String, LessonCompletion>> loadAll();
  Future<void> save(LessonCompletion completion);
}
