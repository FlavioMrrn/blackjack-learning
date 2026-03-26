import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/achievements/presentation/achievements_screen.dart';
import '../../features/blackjack/presentation/blackjack_trainer_screen.dart';
import '../../features/drills/flash_cards/presentation/flash_card_drill_screen.dart';
import '../../features/drills/presentation/training_hub_screen.dart';
import '../../features/drills/running_count/presentation/running_count_screens.dart';
import '../../features/drills/true_count/presentation/true_count_screens.dart';
import '../../features/home/presentation/home_dashboard_screen.dart';
import '../../features/learn/presentation/learn_screens.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shoe_simulator/presentation/shoe_simulator_screens.dart';
import '../../features/stats/presentation/session_result_screen.dart';
import '../../features/stats/presentation/stats_screens.dart';
import '../../domain/entities/session_result.dart';
import '../../shared/models/drill_models.dart';
import '../../shared/widgets/app_shell_scaffold.dart';

final appRouterProvider = Provider<GoRouter>((Ref ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (BuildContext context, GoRouterState state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (BuildContext context, GoRouterState state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state, StatefulNavigationShell shell) {
          return AppShellScaffold(currentIndex: shell.currentIndex, child: shell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (BuildContext context, GoRouterState state) => const HomeDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/learn',
                builder: (BuildContext context, GoRouterState state) => const LearnIndexScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/training',
                builder: (BuildContext context, GoRouterState state) => const TrainingHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/shoe',
                builder: (BuildContext context, GoRouterState state) => const ShoeSimulatorSetupScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/stats',
                builder: (BuildContext context, GoRouterState state) => const StatsOverviewScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                builder: (BuildContext context, GoRouterState state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/learn/:lessonId',
        builder: (BuildContext context, GoRouterState state) {
          return LessonDetailScreen(lessonId: state.pathParameters['lessonId']!);
        },
      ),
      GoRoute(
        path: '/learn/:lessonId/quiz',
        builder: (BuildContext context, GoRouterState state) {
          return LessonQuizScreen(lessonId: state.pathParameters['lessonId']!);
        },
      ),
      GoRoute(
        path: '/training/flash',
        builder: (BuildContext context, GoRouterState state) => const FlashCardDrillScreen(),
      ),
      GoRoute(
        path: '/training/blackjack',
        builder: (BuildContext context, GoRouterState state) => const BlackjackTrainerScreen(),
      ),
      GoRoute(
        path: '/training/running/setup',
        builder: (BuildContext context, GoRouterState state) => const RunningCountSetupScreen(),
      ),
      GoRoute(
        path: '/training/running/play',
        builder: (BuildContext context, GoRouterState state) => RunningCountPlayScreen(
          config: state.extra as RunningCountConfig? ??
              const RunningCountConfig(
                cardCount: 10,
                autoAdvance: false,
                hidePreviousCards: false,
                speedMs: 1200,
              ),
        ),
      ),
      GoRoute(
        path: '/training/running/correction',
        builder: (BuildContext context, GoRouterState state) => RunningCountCorrectionScreen(
          result: state.extra! as RunningCountExerciseResult,
        ),
      ),
      GoRoute(
        path: '/training/true/setup',
        builder: (BuildContext context, GoRouterState state) => const TrueCountSetupScreen(),
      ),
      GoRoute(
        path: '/training/true/play',
        builder: (BuildContext context, GoRouterState state) => TrueCountPlayScreen(
          config: state.extra as TrueCountConfig? ??
              const TrueCountConfig(rounds: 5, multipleChoice: true),
        ),
      ),
      GoRoute(
        path: '/shoe/play',
        builder: (BuildContext context, GoRouterState state) => ShoeSimulatorPlayScreen(
          config: state.extra! as ShoeSimulatorConfig,
        ),
      ),
      GoRoute(
        path: '/stats/weaknesses',
        builder: (BuildContext context, GoRouterState state) => const StatsWeaknessesScreen(),
      ),
      GoRoute(
        path: '/achievements',
        builder: (BuildContext context, GoRouterState state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (BuildContext context, GoRouterState state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/session-result',
        builder: (BuildContext context, GoRouterState state) =>
            SessionResultScreen(result: state.extra! as SessionResult),
      ),
    ],
  );
});
