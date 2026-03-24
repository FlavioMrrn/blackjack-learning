# Hi-Lo Trainer

Application Flutter mobile-first pour apprendre le comptage de cartes au blackjack avec le système Hi-Lo.  
Langue par défaut: français. L’architecture est pensée pour Android et iOS, avec Riverpod, go_router et une persistance locale Hive.

## Objectif

Hi-Lo Trainer sert à:

- apprendre les bases du card counting
- pratiquer la reconnaissance instantanée des valeurs Hi-Lo
- travailler le running count et le true count
- simuler une chaussure multi-decks
- suivre une progression locale avec XP, niveau, badges et statistiques

## Disclaimer éducatif

Application éducative destinée à l’apprentissage du système Hi-Lo au blackjack. Elle ne garantit aucun gain et ne remplace pas la connaissance des lois locales ni des règles spécifiques des casinos.

## Fonctionnalités incluses

- splash screen et onboarding avec disclaimer
- navigation principale mobile via `NavigationBar`
- dashboard d’accueil avec progression, défi du jour et CTA rapides
- module `Apprendre` avec leçons en français et quiz intégrés
- drill flash `+1 / 0 / -1`
- drill running count avec setup, séquence et correction détaillée
- drill true count avec convention d’arrondi documentée
- simulation de chaussure avec decks configurables et pénétration
- statistiques locales, points faibles et courbe de progression
- badges/succès stockés localement
- paramètres: thème, langue, sons, vibrations, conseils, mode débutant/expert
- thème clair/sombre
- architecture propre et extensible

## Règle Hi-Lo implémentée

- `2, 3, 4, 5, 6 = +1`
- `7, 8, 9 = 0`
- `10, J, Q, K, A = -1`

### Running Count

Le running count cumule les valeurs Hi-Lo carte après carte.

### True Count

Dans l’application:

`True Count = Running Count / Decks Restants`

Convention d’arrondi utilisée partout:

- arrondi vers zéro avec `truncate()`

Exemple:

- running count `+6`
- decks restants `2.4`
- true count brut `2.5`
- true count retenu dans l’app `+2`

## Stack technique

- Flutter stable
- Dart null-safety
- `flutter_riverpod`
- `go_router`
- `hive` + `hive_flutter`
- `flutter_localizations`
- `intl`

## Structure du projet

```text
lib/
  app/
    app.dart
    app_providers.dart
    localization/
    router/
    theme/
  core/
    constants/
    extensions/
    utils/
  data/
    local/
    repositories/
  domain/
    entities/
    repositories/
    usecases/
  features/
    achievements/
    drills/
      flash_cards/
      running_count/
      true_count/
    home/
    learn/
    onboarding/
    settings/
    shoe_simulator/
    stats/
  shared/
    models/
    services/
    widgets/
test/
  domain/
  widgets/
```

## Démarrage local

Depuis le dossier du projet:

```bash
flutter pub get
flutter run
```

## Commandes utiles

Tests:

```bash
flutter test
```

Analyse statique:

```bash
flutter analyze
```

Si vous ajoutez plus tard `freezed` / `json_serializable`:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Le projet actuel n’utilise pas de génération de code.

## Assets

Le projet est préparé pour:

- `assets/cards/`
- `assets/images/`
- `assets/icons/`
- `assets/audio/`

Les images de cartes fournies dans `png/` ont été copiées dans `assets/cards/`.

### Pack de cartes attendu

Format actuellement mappé:

- `assets/cards/ace_of_spades.png`
- `assets/cards/10_of_hearts.png`
- `assets/cards/king_of_clubs.png`

Si certaines cartes manquent, `PlayingCardWidget` affiche automatiquement un placeholder Flutter.

## Écrans présents

- Splash
- Onboarding
- Dashboard accueil
- Index apprentissage
- Détail de leçon
- Quiz de leçon
- Drill flash
- Setup running count
- Play running count
- Correction running count
- Setup true count
- Play true count
- Setup simulation de chaussure
- Play simulation de chaussure
- Résultat de session
- Vue statistiques
- Vue points faibles
- Succès
- Paramètres
- À propos / disclaimer

## Données de première expérience

Au premier lancement:

- création des préférences par défaut
- création des statistiques vides
- seed de badges verrouillés
- génération locale du défi du jour
- onboarding guidé avec disclaimer

## Tests inclus

Tests unitaires:

- `HiLoValueResolver`
- `RunningCountCalculator`
- `TrueCountCalculator`

Tests widget:

- `HomeDashboardScreen`
- `FlashCardDrillScreen`

## Notes UX mobile

- orientation portrait forcée
- UI pensée pour smartphone
- boutons grands et utilisables à une main
- navigation rapide via bottom navigation
- widgets découpés pour limiter les rebuilds globaux
- placeholders de cartes pour garder une exécution immédiate

## Limites actuelles du MVP

- pas de sons/vibrations réellement branchés
- pas de génération de code Freezed
- pas encore de moteur adaptatif avancé par difficulté réelle
- simulateur de chaussure volontairement simple côté feedback

## Pistes d’amélioration

- ajouter audio léger et haptics natifs
- ajouter le swipe sur drill flash
- enrichir les leçons et les quiz
- ajouter historique détaillé de sessions et filtres avancés
- introduire stratégie de base en module séparé
- ajouter plus de langues via fichiers ARB
- brancher un moteur adaptatif plus poussé selon les erreurs récurrentes
