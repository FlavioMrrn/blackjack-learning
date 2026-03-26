import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/build_context_x.dart';

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    required this.child,
    required this.currentIndex,
    super.key,
  });

  final Widget child;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              scheme.primary.withValues(alpha: 0.08),
              Theme.of(context).scaffoldBackgroundColor,
              scheme.secondary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(child: child),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (int index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/learn');
            case 2:
              context.go('/training');
            case 3:
              context.go('/shoe');
            case 4:
              context.go('/stats');
            case 5:
              context.go('/settings');
          }
        },
        destinations: <NavigationDestination>[
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: context.l10n.home),
          NavigationDestination(icon: const Icon(Icons.school_outlined), label: context.l10n.learn),
          NavigationDestination(icon: const Icon(Icons.flash_on_outlined), label: context.l10n.training),
          NavigationDestination(icon: const Icon(Icons.style_outlined), label: context.l10n.shoe),
          NavigationDestination(icon: const Icon(Icons.bar_chart_outlined), label: context.l10n.stats),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: context.l10n.settings),
        ],
      ),
    );
  }
}
