import 'package:hive/hive.dart';

import '../../domain/entities/user_stats.dart';
import '../../domain/repositories/app_repositories.dart';
import '../local/box_names.dart';

class StatsRepositoryImpl implements StatsRepository {
  StatsRepositoryImpl(this._box);

  factory StatsRepositoryImpl.create() => StatsRepositoryImpl(Hive.box<dynamic>(BoxNames.stats));

  final Box<dynamic> _box;

  @override
  Future<UserStats> load() async {
    final Map<dynamic, dynamic> raw = Map<dynamic, dynamic>.from(
      _box.get('user', defaultValue: UserStats.initial().toMap()) as Map,
    );
    return UserStats.fromMap(raw);
  }

  @override
  Future<void> save(UserStats stats) async {
    await _box.put('user', stats.toMap());
  }
}
