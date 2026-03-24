import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hilo_trainer/app/app_providers.dart';
import 'package:hilo_trainer/domain/entities/achievement.dart';
import 'package:hilo_trainer/domain/entities/user_stats.dart';
import 'package:hilo_trainer/features/drills/flash_cards/presentation/flash_card_drill_screen.dart';

class _FakeSettingsNotifier extends SettingsNotifier {
  @override
  Future<AppSettings> build() async => const AppSettings();
}

class _FakeStatsNotifier extends UserStatsNotifier {
  @override
  Future<UserStats> build() async => UserStats.initial();
}

class _FakeAchievementsNotifier extends AchievementsNotifier {
  @override
  Future<List<Achievement>> build() async => const <Achievement>[];
}

void main() {
  testWidgets('permet de démarrer un drill flash et affiche les réponses', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          settingsProvider.overrideWith(_FakeSettingsNotifier.new),
          userStatsProvider.overrideWith(_FakeStatsNotifier.new),
          achievementsProvider.overrideWith(_FakeAchievementsNotifier.new),
        ],
        child: const MaterialApp(home: FlashCardDrillScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Démarrer'), findsOneWidget);

    await tester.tap(find.text('Démarrer'));
    await tester.pumpAndSettle();

    expect(find.text('+1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    expect(find.text('Terminer la session'), findsOneWidget);
  });
}
