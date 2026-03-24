import '../../domain/entities/session_result.dart';
import '../../domain/entities/user_stats.dart';

class StatsService {
  const StatsService();

  UserStats applySession({
    required UserStats stats,
    required SessionResult result,
  }) {
    return stats.addSession(result);
  }
}
