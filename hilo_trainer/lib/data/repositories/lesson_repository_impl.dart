import '../../domain/repositories/app_repositories.dart';
import '../../shared/models/lesson.dart';

class LessonRepositoryImpl implements LessonRepository {
  const LessonRepositoryImpl();

  @override
  List<Lesson> fetchLessons() {
    return const <Lesson>[
      Lesson(
        id: 'intro',
        title: 'Introduction au comptage',
        subtitle: 'Pourquoi le Hi-Lo existe et ce qu’il peut réellement apporter.',
        durationMinutes: 4,
        sections: <String>[
          'Le blackjack est un jeu où la composition du sabot influence légèrement l’avantage de la table.',
          'Compter les cartes consiste à suivre si les cartes hautes ou basses sont surreprésentées dans les cartes restantes.',
          'Le système Hi-Lo est pédagogique car il réduit chaque carte à trois valeurs: +1, 0 ou -1.',
        ],
        takeaways: <String>[
          'Le comptage ne garantit jamais un gain.',
          'Le but est d’estimer la composition restante du sabot.',
          'La vitesse et la précision comptent autant que la théorie.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Quel est le rôle du running count ?',
            options: <String>[
              'Suivre l’avantage estimé carte après carte',
              'Calculer automatiquement la mise idéale',
              'Prédire la prochaine carte exacte',
            ],
            correctIndex: 0,
            explanation: 'Le running count résume le biais du sabot à un instant donné.',
          ),
        ],
      ),
      Lesson(
        id: 'values',
        title: 'Valeurs Hi-Lo',
        subtitle: 'Les groupes de cartes et leur impact sur le compte.',
        durationMinutes: 5,
        sections: <String>[
          'Les cartes 2 à 6 valent +1 car leur sortie laisse proportionnellement plus de grosses cartes dans le sabot.',
          'Les cartes 7, 8 et 9 valent 0: elles ont un impact neutre dans cette simplification.',
          'Les 10, figures et As valent -1 car leur sortie retire des cartes fortes du sabot.',
        ],
        takeaways: <String>[
          '2-6 = +1',
          '7-9 = 0',
          '10-J-Q-K-A = -1',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Quelle valeur a un As en Hi-Lo ?',
            options: <String>['+1', '0', '-1'],
            correctIndex: 2,
            explanation: 'As et dixs diminuent le running count.',
          ),
          LessonQuizQuestion(
            prompt: 'Quelle carte est neutre ?',
            options: <String>['5', '8', 'K'],
            correctIndex: 1,
            explanation: '7, 8 et 9 valent 0.',
          ),
        ],
      ),
      Lesson(
        id: 'running-count',
        title: 'Running count',
        subtitle: 'Cumuler les valeurs sans perdre le fil.',
        durationMinutes: 6,
        sections: <String>[
          'On démarre à 0 au mélange.',
          'Chaque carte vue modifie le compteur selon sa valeur Hi-Lo.',
          'Exemple: 5, K, 3, 8 donne +1, 0, +1, +1 donc un running count final de +1.',
        ],
        takeaways: <String>[
          'Toujours repartir à 0 après un mélange.',
          'Additionner mentalement sans recalculer toute la séquence.',
          'S’entraîner à cadence croissante.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Séquence: 6, A, 4, 9. Running count final ?',
            options: <String>['+1', '+2', '0'],
            correctIndex: 0,
            explanation: '+1, -1, +1, 0 = +1.',
          ),
        ],
      ),
      Lesson(
        id: 'true-count',
        title: 'True count',
        subtitle: 'Normaliser le running count en fonction des decks restants.',
        durationMinutes: 7,
        sections: <String>[
          'Le true count prend en compte la taille du sabot restant.',
          'Dans l’application: True Count = Running Count / Decks Restants.',
          'Convention utilisée partout dans l’app: arrondi vers zéro avec truncate().',
        ],
        takeaways: <String>[
          'Plus il reste peu de cartes, plus un même running count est significatif.',
          'Toujours estimer les decks restants avant de diviser.',
          'L’arrondi doit rester cohérent.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Running count +6 avec 2.4 decks restants donne ?',
            options: <String>['+2', '+3', '+4'],
            correctIndex: 0,
            explanation: '6 / 2.4 = 2.5, arrondi vers zéro => +2. Ici le bon résultat est +2.',
          ),
        ],
      ),
    ];
  }

  @override
  Lesson? findById(String id) {
    for (final Lesson lesson in fetchLessons()) {
      if (lesson.id == id) {
        return lesson;
      }
    }
    return null;
  }
}
