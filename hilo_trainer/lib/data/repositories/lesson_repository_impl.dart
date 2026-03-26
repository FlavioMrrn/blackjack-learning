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
        subtitle: 'Comprendre pourquoi le Hi-Lo fonctionne, et pourquoi il ne suffit pas à lui seul.',
        durationMinutes: 9,
        levelLabel: 'Débutant',
        objectives: <String>[
          'Comprendre ce que le comptage mesure réellement.',
          'Distinguer avantage théorique et gains garantis.',
          'Identifier les limites pratiques dès le départ.',
        ],
        blocks: <LessonBlock>[
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'Le principe',
            body:
                'Au blackjack, toutes les cartes ne produisent pas le même effet. Quand beaucoup de petites cartes ont déjà été vues, les grosses cartes restantes deviennent proportionnellement plus nombreuses. Cela peut légèrement favoriser le joueur, car les 10 et les As aident à faire des blackjacks, à doubler efficacement et à mettre le croupier sous pression.',
          ),
          LessonBlock(
            type: LessonBlockType.highlight,
            title: 'Pourquoi cela marche théoriquement',
            body:
                'Le comptage ne lit pas l’avenir. Il détecte seulement si le sabot restant est plus riche en cartes fortes ou en cartes faibles que la normale.',
            bullets: <String>[
              'Plus de 10 et d’As restants augmente la fréquence des blackjacks.',
              'Le croupier risque davantage de dépasser sur certaines situations.',
              'Le joueur profite mieux des doubles et des splits dans des contextes favorables.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.example,
            title: 'Exemple concret',
            body:
                'Imagine une chaussure où beaucoup de 2, 3, 4, 5 et 6 viennent de sortir. Le running count monte. Cela signifie qu’il reste relativement plus de 10, figures et As. Le prochain coup n’est pas prédit, mais la composition globale devient plus intéressante pour le joueur que celle d’un sabot neutre.',
          ),
          LessonBlock(
            type: LessonBlockType.warning,
            title: 'Ce que le comptage ne fait pas',
            body:
                'Le comptage ne garantit ni victoire rapide, ni session gagnante. Il n’élimine pas la variance et ne remplace pas une stratégie de base solide.',
            bullets: <String>[
              'Une bonne décision peut perdre sur un coup donné.',
              'Un count favorable peut durer peu de temps.',
              'Sans discipline, le comptage devient inutile en conditions réelles.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'Théorie vs application',
            body:
                'Savoir réciter les valeurs Hi-Lo est une étape. Savoir les appliquer à vitesse réelle, pendant que le croupier distribue, que les mises bougent et que plusieurs mains sont visibles, est une compétence différente. C’est pour cela que l’entraînement progressif est indispensable.',
          ),
          LessonBlock(
            type: LessonBlockType.challenge,
            title: 'Mini défi mental',
            body:
                'Regarde mentalement cette séquence : 4, K, 6, 8, A. Essaie d’annoncer le running count final en moins de trois secondes avant de vérifier dans les drills.',
          ),
        ],
        takeaways: <String>[
          'Le comptage suit la composition restante du sabot, pas la prochaine carte.',
          'Le Hi-Lo est utile parce qu’il simplifie une information complexe en +1 / 0 / -1.',
          'La théorie ne suffit pas : précision, discipline et vitesse sont décisives.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Pourquoi le comptage de cartes peut-il théoriquement aider le joueur ?',
            options: <String>[
              'Parce qu’il montre si le sabot restant est plus riche en grosses ou petites cartes',
              'Parce qu’il permet de connaître la prochaine carte à coup sûr',
              'Parce qu’il annule l’avantage du casino sur chaque main',
            ],
            correctIndex: 0,
            explanation:
                'Le comptage sert à estimer la composition restante du sabot, pas à prédire une carte précise.',
          ),
          LessonQuizQuestion(
            prompt: 'Quelle affirmation est correcte ?',
            options: <String>[
              'Un count positif garantit une session gagnante',
              'Le comptage réduit l’incertitude mais ne supprime pas la variance',
              'Connaître les valeurs Hi-Lo suffit pour jouer correctement en casino',
            ],
            correctIndex: 1,
            explanation:
                'Même avec un avantage théorique, une session peut rester perdante à cause de la variance et d’erreurs pratiques.',
          ),
        ],
      ),
      Lesson(
        id: 'values',
        title: 'Valeurs Hi-Lo',
        subtitle: 'Mémoriser vite, comprendre le sens des groupes, éviter les confusions classiques.',
        durationMinutes: 10,
        levelLabel: 'Débutant',
        objectives: <String>[
          'Associer chaque groupe de cartes à sa valeur Hi-Lo.',
          'Comprendre pourquoi une carte basse vaut +1 et une carte haute vaut -1.',
          'Éviter les erreurs de mémorisation les plus fréquentes.',
        ],
        blocks: <LessonBlock>[
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'Les trois groupes',
            body:
                'Le Hi-Lo classe toutes les cartes en trois familles simples. Ce découpage est assez grossier pour être rapide, mais assez précis pour rester utile en situation réelle.',
            bullets: <String>[
              '2, 3, 4, 5, 6 = +1',
              '7, 8, 9 = 0',
              '10, J, Q, K, A = -1',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.example,
            title: 'Pourquoi 2 à 6 valent +1',
            body:
                'Quand une petite carte sort, elle n’est plus disponible pour aider le croupier à construire des mains intermédiaires. Le sabot restant contient alors proportionnellement plus de grosses cartes. Le count monte donc de +1.',
          ),
          LessonBlock(
            type: LessonBlockType.example,
            title: 'Pourquoi 10 et As valent -1',
            body:
                'Quand une grosse carte quitte le sabot, elle ne pourra plus servir à faire un blackjack, renforcer un double ou provoquer plus souvent un bust du croupier. Le count descend donc de -1.',
          ),
          LessonBlock(
            type: LessonBlockType.highlight,
            title: 'Astuce de mémorisation',
            body:
                'Pense en trois blocs : petites cartes qui aident le count, milieu neutre, grosses cartes qui font baisser le count.',
          ),
          LessonBlock(
            type: LessonBlockType.warning,
            title: 'Erreur fréquente',
            body:
                'Les débutants mélangent souvent le 9 avec les grosses cartes ou oublient que l’As vaut -1 en Hi-Lo. Il faut automatiser la réponse sans hésitation.',
            bullets: <String>[
              '9 reste neutre.',
              'L’As ne vaut pas 0 en Hi-Lo.',
              'Les figures suivent la même logique que le 10.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.challenge,
            title: 'Mini défi mental',
            body:
                'Sans écrire, donne la valeur Hi-Lo de cette série : A, 8, 5, Q, 3, 9. Puis vérifie si tu as répondu instantanément pour chaque carte.',
          ),
        ],
        takeaways: <String>[
          '2 à 6 = +1, 7 à 9 = 0, 10 à As = -1.',
          'Le but est l’automatisme, pas la réflexion lente.',
          'Une hésitation répétée sur une carte ruine le rythme en session réelle.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Quelle valeur Hi-Lo a un As ?',
            options: <String>['+1', '0', '-1'],
            correctIndex: 2,
            explanation: 'En Hi-Lo, l’As fait partie du groupe des cartes fortes et vaut -1.',
          ),
          LessonQuizQuestion(
            prompt: 'Quelle carte est neutre ?',
            options: <String>['6', '8', 'Roi'],
            correctIndex: 1,
            explanation: 'Le 8 fait partie du groupe 7-8-9, donc vaut 0.',
          ),
          LessonQuizQuestion(
            prompt: 'Pourquoi une carte basse vue fait-elle monter le count ?',
            options: <String>[
              'Parce qu’elle laisse proportionnellement plus de grosses cartes dans le sabot',
              'Parce qu’elle rend la prochaine carte forcément élevée',
              'Parce qu’elle réduit le nombre de decks restants à elle seule',
            ],
            correctIndex: 0,
            explanation:
                'Le count résume un déséquilibre global du sabot restant, pas une certitude sur le tirage suivant.',
          ),
        ],
      ),
      Lesson(
        id: 'running-count',
        title: 'Running count',
        subtitle: 'Maintenir le total à vitesse réelle sans revenir en arrière mentalement.',
        durationMinutes: 11,
        levelLabel: 'Débutant → Intermédiaire',
        objectives: <String>[
          'Savoir démarrer à 0 et mettre à jour le compte à chaque carte vue.',
          'Apprendre à rester fluide même sur de longues séquences.',
          'Repérer les erreurs de méthode qui ralentissent le calcul.',
        ],
        blocks: <LessonBlock>[
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'Définition',
            body:
                'Le running count est la somme cumulée des valeurs Hi-Lo des cartes déjà vues depuis le dernier mélange. Il évolue en continu et constitue la base de tout le reste.',
          ),
          LessonBlock(
            type: LessonBlockType.highlight,
            title: 'Méthode propre',
            body:
                'Ne recalcule jamais la séquence complète. Mets à jour le total carte après carte.',
            bullets: <String>[
              'Tu pars de 0 au début du sabot.',
              'Tu ajoutes ou retires la valeur de chaque carte révélée.',
              'Tu gardes un seul nombre en tête en permanence.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.example,
            title: 'Exemple progressif',
            body: 'Séquence : 5, K, 3, 8, A.',
            bullets: <String>[
              'Départ à 0',
              '5 -> +1',
              'K -> retour à 0',
              '3 -> +1',
              '8 -> reste à +1',
              'A -> retour à 0',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'En session réelle',
            body:
                'Le running count doit absorber les cartes du joueur, du croupier et des autres places. La vraie difficulté n’est pas le calcul arithmétique, mais le maintien du focus dans un flux rapide et parfois désordonné.',
          ),
          LessonBlock(
            type: LessonBlockType.warning,
            title: 'Erreurs classiques',
            body:
                'Les erreurs viennent souvent plus du rythme que de la théorie.',
            bullets: <String>[
              'Perdre le fil après un paquet de cartes rapides.',
              'Vouloir revérifier mentalement toute la séquence.',
              'Oublier une carte cachée révélée en fin de coup.',
              'Compter uniquement sa main et ignorer la table.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.challenge,
            title: 'Mini défi mental',
            body:
                'Essaie cette séquence sans support : 2, 6, Q, 9, 4, A, 7, 5. Ton objectif n’est pas seulement le bon résultat, mais une réponse instantanée et stable.',
          ),
        ],
        takeaways: <String>[
          'Le running count est un cumul dynamique depuis le dernier mélange.',
          'Le bon réflexe est d’actualiser un seul total, pas de recalculer.',
          'La vitesse propre et la concentration valent autant que la règle de calcul.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Séquence : 6, A, 4, 9. Quel est le running count final ?',
            options: <String>['+1', '+2', '0'],
            correctIndex: 0,
            explanation: '+1, -1, +1, 0 donne un total final de +1.',
          ),
          LessonQuizQuestion(
            prompt: 'Quel réflexe est le plus efficace ?',
            options: <String>[
              'Recalculer régulièrement toute la séquence',
              'Mettre à jour un total unique au fil des cartes',
              'Attendre la fin du coup pour compter toutes les cartes'
            ],
            correctIndex: 1,
            explanation:
                'Le running count doit rester vivant en permanence, sinon le rythme réel te rattrape.',
          ),
        ],
      ),
      Lesson(
        id: 'true-count',
        title: 'True count',
        subtitle: 'Transformer un count brut en information réellement exploitable sur une chaussure multi-decks.',
        durationMinutes: 12,
        levelLabel: 'Intermédiaire',
        objectives: <String>[
          'Comprendre la différence entre running count et true count.',
          'Estimer les decks restants avec suffisamment de cohérence.',
          'Éviter les erreurs de division et d’interprétation.',
        ],
        blocks: <LessonBlock>[
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'Pourquoi le running count ne suffit pas',
            body:
                'Un running count de +6 n’a pas le même sens s’il reste six decks ou seulement un deck et demi. Le true count sert à ramener ce déséquilibre à une base comparable en tenant compte du volume de cartes restantes.',
          ),
          LessonBlock(
            type: LessonBlockType.highlight,
            title: 'Formule utilisée dans l’app',
            body:
                'True count = Running count / Decks restants, avec un arrondi vers zéro via truncate(). Cela garde un comportement cohérent sur tous les écrans.',
          ),
          LessonBlock(
            type: LessonBlockType.example,
            title: 'Exemple concret',
            body:
                'Si le running count est à +6 et qu’il reste environ 2,4 decks, alors 6 / 2,4 = 2,5. Avec la convention de l’app, le true count affiché est +2.',
          ),
          LessonBlock(
            type: LessonBlockType.paragraph,
            title: 'L’estimation des decks restants',
            body:
                'La vraie difficulté est souvent là. Il faut apprendre à juger rapidement la quantité de cartes restante dans la chaussure. Une estimation imparfaite mais cohérente vaut mieux qu’une pseudo-précision lente.',
            bullets: <String>[
              'Visualise des blocs d’un demi-deck.',
              'Reste cohérent dans ta manière d’arrondir.',
              'Ne bloque pas ton jeu pour chercher une précision irréaliste.',
            ],
          ),
          LessonBlock(
            type: LessonBlockType.warning,
            title: 'Erreur fréquente',
            body:
                'Beaucoup de débutants voient un running count positif et en déduisent immédiatement “avantage”. En multi-decks, ce raccourci est faux si le sabot restant est encore très profond.',
          ),
          LessonBlock(
            type: LessonBlockType.challenge,
            title: 'Mini défi mental',
            body:
                'Trouve rapidement le true count pour ces trois cas : RC +4 avec 4 decks, RC +5 avec 1,5 deck, RC -3 avec 2 decks. L’objectif est de sentir l’échelle du count, pas seulement de faire une division scolaire.',
          ),
        ],
        takeaways: <String>[
          'Le running count mesure un déséquilibre brut ; le true count le normalise.',
          'L’estimation des decks restants est une compétence à part entière.',
          'Un true count cohérent vaut plus qu’un calcul théoriquement parfait mais trop lent.',
        ],
        quiz: <LessonQuizQuestion>[
          LessonQuizQuestion(
            prompt: 'Quelle est la meilleure description du true count ?',
            options: <String>[
              'Le running count ajusté selon les decks restants',
              'Le nombre total de grosses cartes vues',
              'Le score exact du joueur sur la main suivante',
            ],
            correctIndex: 0,
            explanation:
                'Le true count sert à comparer un running count en fonction de la profondeur de la chaussure.',
          ),
          LessonQuizQuestion(
            prompt: 'Running count +6 avec 2,4 decks restants donne ?',
            options: <String>['+2', '+3', '+4'],
            correctIndex: 0,
            explanation:
                '6 / 2,4 = 2,5 puis l’application tronque vers zéro, donc +2.',
          ),
          LessonQuizQuestion(
            prompt: 'Quelle erreur est la plus fréquente ?',
            options: <String>[
              'Confondre running count positif et avantage immédiat',
              'Considérer que l’As vaut -1',
              'Repartir à zéro après un mélange',
            ],
            correctIndex: 0,
            explanation:
                'Un running count positif reste difficile à interpréter sans la profondeur du sabot.',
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
