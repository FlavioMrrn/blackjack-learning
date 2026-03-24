import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/achievement.dart';
import '../../domain/entities/user_stats.dart';
import '../../shared/services/seed_service.dart';
import 'box_names.dart';

class AppBootstrap {
  const AppBootstrap._();

  static Future<void> ensureInitialized() async {
    await Hive.initFlutter();
    await Future.wait(<Future<void>>[
      Hive.openBox<dynamic>(BoxNames.settings),
      Hive.openBox<dynamic>(BoxNames.stats),
      Hive.openBox<dynamic>(BoxNames.achievements),
      Hive.openBox<dynamic>(BoxNames.challenge),
    ]);
    final SeedService seedService = SeedService();
    final Box<dynamic> settingsBox = Hive.box<dynamic>(BoxNames.settings);
    final Box<dynamic> statsBox = Hive.box<dynamic>(BoxNames.stats);
    final Box<dynamic> achievementsBox = Hive.box<dynamic>(BoxNames.achievements);
    if (!settingsBox.containsKey('app')) {
      await settingsBox.put('app', const AppSettings().toMap());
    }
    if (!statsBox.containsKey('user')) {
      await statsBox.put('user', UserStats.initial().toMap());
    }
    if (!achievementsBox.containsKey('items')) {
      await achievementsBox.put(
        'items',
        seedService.seedAchievements().map((Achievement entry) => entry.toMap()).toList(),
      );
    }
  }
}
