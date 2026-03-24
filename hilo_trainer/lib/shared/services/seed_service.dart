import '../../domain/entities/achievement.dart';

class SeedService {
  List<Achievement> seedAchievements() {
    return const <Achievement>[
      Achievement(
        id: 'combo10',
        title: 'Série brûlante',
        description: 'Réussir 10 réponses justes d’affilée.',
        icon: '🔥',
        isUnlocked: false,
        progress: 0,
        target: 10,
      ),
      Achievement(
        id: 'accuracy95',
        title: 'Précision chirurgicale',
        description: 'Atteindre 95 % de précision sur 50 cartes.',
        icon: '🎯',
        isUnlocked: false,
        progress: 0,
        target: 50,
      ),
      Achievement(
        id: 'shoe6',
        title: 'Sabot maîtrisé',
        description: 'Terminer une simulation de 6 decks.',
        icon: '🃏',
        isUnlocked: false,
        progress: 0,
        target: 1,
      ),
      Achievement(
        id: 'streak7',
        title: 'Régularité',
        description: 'Atteindre une série de 7 jours.',
        icon: '📆',
        isUnlocked: false,
        progress: 0,
        target: 7,
      ),
      Achievement(
        id: 'under1s',
        title: 'Reflexes premium',
        description: 'Répondre en moins de 1 seconde en moyenne sur un drill simple.',
        icon: '⚡',
        isUnlocked: false,
        progress: 0,
        target: 1,
      ),
    ];
  }
}
