import 'package:hive/hive.dart';

import '../../domain/repositories/app_repositories.dart';
import '../../shared/models/lesson.dart';
import '../local/box_names.dart';

class LessonProgressRepositoryImpl implements LessonProgressRepository {
  LessonProgressRepositoryImpl(this._box);

  factory LessonProgressRepositoryImpl.create() =>
      LessonProgressRepositoryImpl(Hive.box<dynamic>(BoxNames.lessonProgress));

  final Box<dynamic> _box;

  @override
  Future<Map<String, LessonCompletion>> loadAll() async {
    final List<dynamic> rawItems = List<dynamic>.from(_box.get('items', defaultValue: <dynamic>[]) as List);
    final Map<String, LessonCompletion> items = <String, LessonCompletion>{};
    for (final dynamic raw in rawItems) {
      final LessonCompletion completion = LessonCompletion.fromMap(Map<dynamic, dynamic>.from(raw as Map));
      items[completion.lessonId] = completion;
    }
    return items;
  }

  @override
  Future<void> save(LessonCompletion completion) async {
    final Map<String, LessonCompletion> items = await loadAll();
    items[completion.lessonId] = completion;
    await _box.put(
      'items',
      items.values.map((LessonCompletion entry) => entry.toMap()).toList(),
    );
  }
}
