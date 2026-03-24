import 'package:hive/hive.dart';

import '../../domain/entities/achievement.dart';
import '../../domain/repositories/app_repositories.dart';
import '../local/box_names.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  AchievementRepositoryImpl(this._box);

  factory AchievementRepositoryImpl.create() {
    return AchievementRepositoryImpl(Hive.box<dynamic>(BoxNames.achievements));
  }

  final Box<dynamic> _box;

  @override
  Future<List<Achievement>> load() async {
    final List<dynamic> raw = (_box.get('items', defaultValue: <dynamic>[]) as List<dynamic>);
    return raw
        .map((dynamic entry) => Achievement.fromMap(Map<dynamic, dynamic>.from(entry as Map)))
        .toList();
  }

  @override
  Future<void> save(List<Achievement> achievements) async {
    await _box.put(
      'items',
      achievements.map((Achievement entry) => entry.toMap()).toList(),
    );
  }
}
