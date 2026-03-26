import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/drill_models.dart';
import '../../../shared/widgets/info_card.dart';
import '../../../shared/widgets/stat_tile.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(userStatsProvider).valueOrNull;
    final challenge = ref.watch(dailyChallengeProvider).valueOrNull;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text('Bonjour', style: Theme.of(context).textTheme.labelLarge),
        Text('Tableau de bord Hi-Lo', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Progression globale',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LinearProgressIndicator(
                value: ((stats?.xp ?? 0) % 150) / 150,
                minHeight: 12,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 12),
              Text('Niveau ${stats?.level ?? 1} • ${stats?.xp ?? 0} XP'),
              const SizedBox(height: 8),
              Text('Prochain palier : ${stats?.xpToNextLevel ?? 150} XP'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: <Widget>[
            StatTile(label: 'Précision', value: AppFormatters.percent(stats?.globalAccuracy ?? 0), icon: Icons.gps_fixed),
            StatTile(label: 'Réponse moy.', value: AppFormatters.seconds(stats?.averageResponseMs ?? 0), icon: Icons.timer_outlined),
            StatTile(label: 'Meilleure série', value: '${stats?.bestCombo ?? 0}', icon: Icons.local_fire_department_outlined),
            StatTile(
              label: 'Dernière session',
              value: stats?.lastTrainingAt == null ? 'Jamais' : AppFormatters.shortDate.format(stats!.lastTrainingAt!),
              icon: Icons.history_outlined,
            ),
          ],
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Actions rapides',
          child: Column(
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: () => context.push('/training/blackjack'),
                icon: const Icon(Icons.casino_outlined),
                label: const Text('Lancer une manche coachée'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.push('/training/flash'),
                icon: const Icon(Icons.flash_on_outlined),
                label: const Text('Commencer un drill flash'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.push('/learn/values'),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Revoir les valeurs Hi-Lo'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.push(
                  '/shoe/play',
                  extra: const ShoeSimulatorConfig(deckCount: 6, penetration: 0.75),
                ),
                icon: const Icon(Icons.style_outlined),
                label: const Text('Lancer une simulation 6 decks'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (challenge != null)
          InfoCard(
            title: 'Défi du jour',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(challenge.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(challenge.description),
                const SizedBox(height: 8),
                Text('Objectif : ${challenge.targetScore}'),
              ],
            ),
          ),
      ],
    );
  }
}
