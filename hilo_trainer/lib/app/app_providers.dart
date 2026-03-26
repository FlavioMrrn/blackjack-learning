import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/achievement_repository_impl.dart';
import '../data/repositories/challenge_repository_impl.dart';
import '../data/repositories/lesson_repository_impl.dart';
import '../data/repositories/lesson_progress_repository_impl.dart';
import '../data/repositories/settings_repository_impl.dart';
import '../data/repositories/stats_repository_impl.dart';
import '../domain/entities/achievement.dart';
import '../domain/entities/card.dart';
import '../domain/entities/daily_challenge.dart';
import '../domain/entities/session_result.dart';
import '../domain/entities/user_stats.dart';
import '../domain/repositories/app_repositories.dart';
import '../domain/usecases/hi_lo_engine.dart';
import '../shared/models/lesson.dart';
import '../shared/services/achievement_service.dart';
import '../shared/services/challenge_service.dart';
import '../shared/services/preferences_service.dart';
import '../shared/services/stats_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (Ref ref) => SettingsRepositoryImpl.create(),
);
final statsRepositoryProvider = Provider<StatsRepository>(
  (Ref ref) => StatsRepositoryImpl.create(),
);
final achievementRepositoryProvider = Provider<AchievementRepository>(
  (Ref ref) => AchievementRepositoryImpl.create(),
);
final challengeRepositoryProvider = Provider<ChallengeRepository>(
  (Ref ref) => ChallengeRepositoryImpl.create(),
);
final lessonRepositoryProvider = Provider<LessonRepository>(
  (Ref ref) => const LessonRepositoryImpl(),
);
final lessonProgressRepositoryProvider = Provider<LessonProgressRepository>(
  (Ref ref) => LessonProgressRepositoryImpl.create(),
);
final preferencesServiceProvider = Provider<PreferencesService>(
  (Ref ref) => const PreferencesService(),
);
final statsServiceProvider = Provider<StatsService>((Ref ref) => const StatsService());
final achievementServiceProvider = Provider<AchievementService>(
  (Ref ref) => const AchievementService(),
);
final challengeServiceProvider = Provider<ChallengeService>(
  (Ref ref) => const ChallengeService(),
);
final hiLoValueResolverProvider = Provider<HiLoValueResolver>(
  (Ref ref) => const HiLoValueResolver(),
);
final deckGeneratorProvider = Provider<DeckGenerator>((Ref ref) => const DeckGenerator());
final shoeGeneratorProvider = Provider<ShoeGenerator>(
  (Ref ref) => ShoeGenerator(ref.read(deckGeneratorProvider)),
);
final runningCountCalculatorProvider = Provider<RunningCountCalculator>(
  (Ref ref) => RunningCountCalculator(ref.read(hiLoValueResolverProvider)),
);
final trueCountCalculatorProvider = Provider<TrueCountCalculator>(
  (Ref ref) => const TrueCountCalculator(),
);

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
final userStatsProvider =
    AsyncNotifierProvider<UserStatsNotifier, UserStats>(UserStatsNotifier.new);
final achievementsProvider =
    AsyncNotifierProvider<AchievementsNotifier, List<Achievement>>(AchievementsNotifier.new);
final dailyChallengeProvider = FutureProvider<DailyChallenge>((Ref ref) async {
  final ChallengeRepository repository = ref.read(challengeRepositoryProvider);
  final ChallengeService service = ref.read(challengeServiceProvider);
  final DailyChallenge? saved = await repository.load();
  final DateTime now = DateTime.now();
  if (saved != null &&
      saved.date.year == now.year &&
      saved.date.month == now.month &&
      saved.date.day == now.day) {
    return saved;
  }
  final DailyChallenge generated = service.generateFor(now);
  await repository.save(generated);
  return generated;
});
final lessonsProvider = Provider<List<Lesson>>(
  (Ref ref) => ref.read(lessonRepositoryProvider).fetchLessons(),
);
final lessonProgressProvider =
    AsyncNotifierProvider<LessonProgressNotifier, Map<String, LessonCompletion>>(
  LessonProgressNotifier.new,
);
final startupProvider = FutureProvider<void>((Ref ref) async {
  await Future.wait<dynamic>(<Future<dynamic>>[
    ref.read(settingsProvider.future),
    ref.read(userStatsProvider.future),
    ref.read(achievementsProvider.future),
    ref.read(dailyChallengeProvider.future),
    ref.read(lessonProgressProvider.future),
  ]);
});

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.read(settingsRepositoryProvider).load();

  Future<void> saveSettings(AppSettings Function(AppSettings current) cb) async {
    final AppSettings next = cb(state.requireValue);
    state = AsyncData(next);
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> reset() async {
    const AppSettings defaults = AppSettings();
    state = const AsyncData(defaults);
    await ref.read(settingsRepositoryProvider).save(defaults);
  }
}

class UserStatsNotifier extends AsyncNotifier<UserStats> {
  @override
  Future<UserStats> build() => ref.read(statsRepositoryProvider).load();

  Future<void> recordSession(SessionResult result) async {
    final StatsService service = ref.read(statsServiceProvider);
    final UserStats updated = service.applySession(stats: state.requireValue, result: result);
    state = AsyncData(updated);
    await ref.read(statsRepositoryProvider).save(updated);
    await ref.read(achievementsProvider.notifier).refresh(updated, result);
  }

  Future<void> reset() async {
    final UserStats cleared = UserStats.initial();
    state = AsyncData(cleared);
    await ref.read(statsRepositoryProvider).save(cleared);
  }
}

class AchievementsNotifier extends AsyncNotifier<List<Achievement>> {
  @override
  Future<List<Achievement>> build() => ref.read(achievementRepositoryProvider).load();

  Future<void> refresh(UserStats stats, SessionResult? latestSession) async {
    final List<Achievement> next = ref.read(achievementServiceProvider).update(
          achievements: state.requireValue,
          stats: stats,
          latestSession: latestSession,
        );
    state = AsyncData(next);
    await ref.read(achievementRepositoryProvider).save(next);
  }

  Future<void> reset() async {
    state = const AsyncData(<Achievement>[]);
  }
}

class LessonProgressNotifier extends AsyncNotifier<Map<String, LessonCompletion>> {
  @override
  Future<Map<String, LessonCompletion>> build() =>
      ref.read(lessonProgressRepositoryProvider).loadAll();

  Future<LessonCompletion> saveQuizResult({
    required String lessonId,
    required int score,
    required int questionCount,
  }) async {
    final LessonCompletion? previous = state.valueOrNull?[lessonId];
    final LessonCompletion next = LessonCompletion(
      lessonId: lessonId,
      bestScore: previous == null ? score : score > previous.bestScore ? score : previous.bestScore,
      questionCount: questionCount,
      completedAt: DateTime.now(),
      isValidated: score >= ((questionCount * 0.7).ceil()),
    );
    final Map<String, LessonCompletion> updated =
        Map<String, LessonCompletion>.from(state.valueOrNull ?? <String, LessonCompletion>{})
          ..[lessonId] = next;
    state = AsyncData(updated);
    await ref.read(lessonProgressRepositoryProvider).save(next);
    return next;
  }
}

class FlashDrillState {
  const FlashDrillState({
    required this.deck,
    required this.index,
    required this.correct,
    required this.total,
    required this.combo,
    required this.bestCombo,
    required this.score,
    required this.errorsByCard,
    required this.responsesMs,
    this.startedAt,
    this.completed = false,
    this.showFeedback = false,
    this.lastAnswerWasCorrect,
  });

  factory FlashDrillState.initial(List<PlayingCard> deck) {
    return FlashDrillState(
      deck: deck,
      index: 0,
      correct: 0,
      total: 0,
      combo: 0,
      bestCombo: 0,
      score: 0,
      errorsByCard: const <String, int>{},
      responsesMs: const <double>[],
    );
  }

  final List<PlayingCard> deck;
  final int index;
  final int correct;
  final int total;
  final int combo;
  final int bestCombo;
  final int score;
  final Map<String, int> errorsByCard;
  final List<double> responsesMs;
  final DateTime? startedAt;
  final bool completed;
  final bool showFeedback;
  final bool? lastAnswerWasCorrect;

  PlayingCard get currentCard => deck[index % deck.length];
  double get averageResponseMs =>
      responsesMs.isEmpty ? 0 : responsesMs.reduce((double a, double b) => a + b) / responsesMs.length;

  FlashDrillState copyWith({
    List<PlayingCard>? deck,
    int? index,
    int? correct,
    int? total,
    int? combo,
    int? bestCombo,
    int? score,
    Map<String, int>? errorsByCard,
    List<double>? responsesMs,
    DateTime? startedAt,
    bool? completed,
    bool? showFeedback,
    bool? lastAnswerWasCorrect,
  }) {
    return FlashDrillState(
      deck: deck ?? this.deck,
      index: index ?? this.index,
      correct: correct ?? this.correct,
      total: total ?? this.total,
      combo: combo ?? this.combo,
      bestCombo: bestCombo ?? this.bestCombo,
      score: score ?? this.score,
      errorsByCard: errorsByCard ?? this.errorsByCard,
      responsesMs: responsesMs ?? this.responsesMs,
      startedAt: startedAt ?? this.startedAt,
      completed: completed ?? this.completed,
      showFeedback: showFeedback ?? this.showFeedback,
      lastAnswerWasCorrect: lastAnswerWasCorrect ?? this.lastAnswerWasCorrect,
    );
  }
}

final flashDrillControllerProvider =
    NotifierProvider.autoDispose<FlashDrillController, FlashDrillState>(FlashDrillController.new);

class FlashDrillController extends AutoDisposeNotifier<FlashDrillState> {
  late final HiLoValueResolver _resolver;
  late final ShoeGenerator _shoeGenerator;

  @override
  FlashDrillState build() {
    _resolver = ref.read(hiLoValueResolverProvider);
    _shoeGenerator = ref.read(shoeGeneratorProvider);
    return FlashDrillState.initial(_shoeGenerator.generate(deckCount: 4, seed: 42));
  }

  void start() {
    state = FlashDrillState.initial(_shoeGenerator.generate(deckCount: 4, seed: Random().nextInt(999999)))
        .copyWith(startedAt: DateTime.now());
  }

  void answer(int value, {required int? maxCards, required Duration responseTime}) {
    final int expected = _resolver.resolve(state.currentCard);
    final bool correct = value == expected;
    final Map<String, int> mistakes = Map<String, int>.from(state.errorsByCard);
    if (!correct) {
      mistakes[state.currentCard.rank.label] = (mistakes[state.currentCard.rank.label] ?? 0) + 1;
    }
    final int nextTotal = state.total + 1;
    final int nextCorrect = state.correct + (correct ? 1 : 0);
    final int nextCombo = correct ? state.combo + 1 : 0;
    final int nextBestCombo = nextCombo > state.bestCombo ? nextCombo : state.bestCombo;
    final int nextScore = state.score + (correct ? 10 + (state.combo * 2) : 0);
    final bool completed = maxCards != null && nextTotal >= maxCards;
    state = state.copyWith(
      index: state.index + 1,
      total: nextTotal,
      correct: nextCorrect,
      combo: nextCombo,
      bestCombo: nextBestCombo,
      score: nextScore,
      errorsByCard: mistakes,
      responsesMs: <double>[...state.responsesMs, responseTime.inMilliseconds.toDouble()],
      completed: completed,
      showFeedback: true,
      lastAnswerWasCorrect: correct,
    );
  }

  void clearFeedback() {
    state = state.copyWith(showFeedback: false);
  }

  SessionResult buildResult() {
    final DateTime end = DateTime.now();
    return SessionResult(
      id: 'flash-${end.millisecondsSinceEpoch}',
      type: SessionType.flashCards,
      startedAt: state.startedAt ?? end,
      endedAt: end,
      correctAnswers: state.correct,
      totalAnswers: state.total,
      averageResponseMs: state.averageResponseMs,
      score: state.score,
      bestCombo: state.bestCombo,
      xpEarned: (state.correct * 4) + state.bestCombo,
      errorsByCard: state.errorsByCard,
      metadata: <String, dynamic>{'mode': 'flash'},
    );
  }
}
