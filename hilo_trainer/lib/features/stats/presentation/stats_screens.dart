import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/user_stats.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/progress_chart.dart';
import '../../../shared/widgets/stat_tile.dart';

class StatsOverviewScreen extends ConsumerWidget {
  const StatsOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserStats? stats = ref.watch(userStatsProvider).valueOrNull;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text('Statistiques', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: <Widget>[
            StatTile(label: 'Sessions', value: '${stats?.totalSessions ?? 0}', icon: Icons.event_note_outlined),
            StatTile(label: 'Temps total', value: '${stats?.totalTrainingSeconds ?? 0}s', icon: Icons.schedule_outlined),
            StatTile(label: 'High score', value: '${stats?.highScore ?? 0}', icon: Icons.emoji_events_outlined),
            StatTile(label: 'Streak', value: '${stats?.currentStreak ?? 0} jours', icon: Icons.calendar_today_outlined),
          ],
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Courbe récente',
          child: ProgressChart(points: stats?.dailyProgress ?? const <DailyProgressPoint>[]),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Précision par mode',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: (stats?.modeAccuracy.entries.toList() ?? <MapEntry<String, double>>[])
                .map(
                  (MapEntry<String, double> entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('${_modeLabel(entry.key)} : ${AppFormatters.percent(entry.value)}'),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.push('/stats/weaknesses'),
          child: const Text('Voir mes points faibles'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => context.push('/achievements'),
          child: const Text('Voir les badges'),
        ),
      ],
    );
  }

  String _modeLabel(String key) {
    switch (key) {
      case 'flashCards':
        return 'Flash cards';
      case 'runningCount':
        return 'Running count';
      case 'trueCount':
        return 'True count';
      case 'shoeSimulator':
        return 'Simulation de chaussure';
      case 'blackjackCoach':
        return 'Blackjack coach';
      default:
        return key;
    }
  }
}

class StatsWeaknessesScreen extends ConsumerWidget {
  const StatsWeaknessesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserStats? stats = ref.watch(userStatsProvider).valueOrNull;
    final List<MapEntry<String, int>> mistakes =
        (stats?.cardMistakes.entries.toList() ?? <MapEntry<String, int>>[])
          ..sort((MapEntry<String, int> a, MapEntry<String, int> b) => b.value.compareTo(a.value));
    return Scaffold(
      appBar: AppBar(title: const Text('Points faibles')),
      body: mistakes.isEmpty
          ? const Center(child: Text('Aucune faiblesse détectée pour le moment.'))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemBuilder: (BuildContext context, int index) {
                final MapEntry<String, int> item = mistakes[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text(item.key)),
                  title: Text('Carte / groupe : ${item.key}'),
                  subtitle: Text('${item.value} erreur(s) cumulées'),
                );
              },
              separatorBuilder: (_, __) => const Divider(),
              itemCount: mistakes.length,
            ),
    );
  }
}
