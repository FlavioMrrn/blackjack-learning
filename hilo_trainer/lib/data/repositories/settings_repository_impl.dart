import 'package:hive/hive.dart';

import '../../domain/entities/user_stats.dart';
import '../../domain/repositories/app_repositories.dart';
import '../local/box_names.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._box);

  factory SettingsRepositoryImpl.create() {
    return SettingsRepositoryImpl(Hive.box<dynamic>(BoxNames.settings));
  }

  final Box<dynamic> _box;

  @override
  Future<AppSettings> load() async {
    final Map<dynamic, dynamic> map = Map<dynamic, dynamic>.from(
      _box.get('app', defaultValue: const AppSettings().toMap()) as Map,
    );
    return AppSettings.fromMap(map);
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _box.put('app', settings.toMap());
  }
}
