import '../../domain/entities/achievement.dart';
import '../../domain/entities/user_stats.dart';
import '../../domain/entities/session_result.dart';

class AchievementService {
  const AchievementService();

  List<Achievement> update({
    required List<Achievement> achievements,
    required UserStats stats,
    required SessionResult? latestSession,
  }) {
    return achievements.map((Achievement achievement) {
      switch (achievement.id) {
        case 'combo10':
          final int progress = stats.bestCombo.clamp(0, achievement.target);
          return _resolve(achievement, progress, progress >= achievement.target);
        case 'accuracy95':
          final int progress = stats.totalAnswers >= 50 && stats.globalAccuracy >= 0.95 ? 50 : 0;
          return _resolve(achievement, progress, progress >= achievement.target);
        case 'shoe6':
          final bool unlocked = latestSession?.type == SessionType.shoeSimulator &&
              latestSession?.metadata['deckCount'] == 6;
          return _resolve(achievement, unlocked ? 1 : achievement.progress, unlocked || achievement.isUnlocked);
        case 'streak7':
          final int progress = stats.currentStreak.clamp(0, achievement.target);
          return _resolve(achievement, progress, progress >= achievement.target);
        case 'under1s':
          final bool fast = latestSession != null &&
              latestSession.type == SessionType.flashCards &&
              latestSession.averageResponseMs < 1000;
          return _resolve(achievement, fast ? 1 : achievement.progress, fast || achievement.isUnlocked);
      }
      return achievement;
    }).toList();
  }

  Achievement _resolve(Achievement achievement, int progress, bool unlocked) {
    return achievement.copyWith(
      progress: progress,
      isUnlocked: unlocked,
      unlockedAt: unlocked && !achievement.isUnlocked ? DateTime.now() : achievement.unlockedAt,
    );
  }
}
