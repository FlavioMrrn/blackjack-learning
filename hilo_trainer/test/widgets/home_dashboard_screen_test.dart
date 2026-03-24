import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hilo_trainer/app/app_providers.dart';
import 'package:hilo_trainer/domain/entities/achievement.dart';
import 'package:hilo_trainer/domain/entities/daily_challenge.dart';
import 'package:hilo_trainer/domain/entities/session_result.dart';
import 'package:hilo_trainer/domain/entities/user_stats.dart';
import 'package:hilo_trainer/features/home/presentation/home_dashboard_screen.dart';

class _FakeSettingsNotifier extends SettingsNotifier {
  @override
  Future<AppSettings> build() async => const AppSettings();
}

class _FakeStatsNotifier extends UserStatsNotifier {
  _FakeStatsNotifier(this._stats);

  final UserStats _stats;

  @override
  Future<UserStats> build() async => _stats;
}

class _FakeAchievementsNotifier extends AchievementsNotifier {
  @override
  Future<List<Achievement>> build() async => const <Achievement>[];
}

void main() {
  testWidgets('affiche les métriques clés et les CTA rapides', (WidgetTester tester) async {
    final UserStats stats = UserStats.initial().addSession(
      SessionResult(
        id: '1',
        type: SessionType.flashCards,
        startedAt: DateTime(2026, 3, 24, 10),
        endedAt: DateTime(2026, 3, 24, 10, 1),
        correctAnswers: 18,
        totalAnswers: 20,
        averageResponseMs: 950,
        score: 200,
        bestCombo: 8,
        xpEarned: 80,
        errorsByCard: const <String, int>{'A': 2},
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          settingsProvider.overrideWith(_FakeSettingsNotifier.new),
          userStatsProvider.overrideWith(() => _FakeStatsNotifier(stats)),
          achievementsProvider.overrideWith(_FakeAchievementsNotifier.new),
          dailyChallengeProvider.overrideWith(
            (Ref ref) async => DailyChallenge(
              date: DateTime(2026, 3, 24),
              type: DailyChallengeType.flash,
              title: '20 cartes flash',
              description: 'Réponds rapidement.',
              targetScore: 240,
              seed: 1,
            ),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: HomeDashboardScreen())),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tableau de bord Hi-Lo'), findsOneWidget);
    expect(find.text('Commencer un drill flash'), findsOneWidget);
    expect(find.text('Défi du jour'), findsOneWidget);
  });
}
