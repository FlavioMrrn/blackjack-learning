import 'package:hive/hive.dart';

import '../../domain/entities/daily_challenge.dart';
import '../../domain/repositories/app_repositories.dart';
import '../local/box_names.dart';

class ChallengeRepositoryImpl implements ChallengeRepository {
  ChallengeRepositoryImpl(this._box);

  factory ChallengeRepositoryImpl.create() {
    return ChallengeRepositoryImpl(Hive.box<dynamic>(BoxNames.challenge));
  }

  final Box<dynamic> _box;

  @override
  Future<DailyChallenge?> load() async {
    final Object? raw = _box.get('today');
    if (raw == null) {
      return null;
    }
    return DailyChallenge.fromMap(Map<dynamic, dynamic>.from(raw as Map));
  }

  @override
  Future<void> save(DailyChallenge challenge) async {
    await _box.put('today', challenge.toMap());
  }
}
