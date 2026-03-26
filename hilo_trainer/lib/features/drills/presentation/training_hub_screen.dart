import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/info_card.dart';

class TrainingHubScreen extends StatelessWidget {
  const TrainingHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Text('S’entraîner', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Valeur instantanée',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Reconnaître +1 / 0 / -1 sur une carte le plus vite possible.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push('/training/flash'),
                child: const Text('Lancer le drill flash'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Running count',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Suivre une séquence de cartes et restituer le compte final.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push('/training/running/setup'),
                child: const Text('Configurer la séquence'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'True count',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Convertir rapidement running count et decks restants.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push('/training/true/setup'),
                child: const Text('Configurer le drill'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Blackjack coach',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Jouer une manche pédagogique, suivre le count et comparer chaque décision à la basic strategy.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.push('/training/blackjack'),
                child: const Text('Lancer le mode blackjack'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Succès',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Suivre les badges débloqués et les objectifs encore verrouillés.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/achievements'),
                child: const Text('Voir les badges'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
