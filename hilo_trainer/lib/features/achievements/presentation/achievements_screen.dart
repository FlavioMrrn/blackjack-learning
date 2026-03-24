import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../domain/entities/achievement.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Achievement> achievements =
        ref.watch(achievementsProvider).valueOrNull ?? const <Achievement>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Badges et succès')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemBuilder: (BuildContext context, int index) {
          final Achievement achievement = achievements[index];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text(achievement.icon)),
            title: Text(achievement.title),
            subtitle: Text(achievement.description),
            trailing: achievement.isUnlocked
                ? const Icon(Icons.check_circle, color: Colors.green)
                : Text('${achievement.progress}/${achievement.target}'),
          );
        },
        separatorBuilder: (_, __) => const Divider(),
        itemCount: achievements.length,
      ),
    );
  }
}
