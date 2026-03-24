import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../core/constants/app_constants.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<void> startup = ref.watch(startupProvider);
    final bool onboardingSeen = ref.watch(settingsProvider).valueOrNull?.onboardingSeen ?? false;
    startup.whenData((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(onboardingSeen ? '/home' : '/onboarding');
      });
    });
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(Icons.style, size: 42),
                ),
                const SizedBox(height: 24),
                Text(AppConstants.appName, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                const Text(
                  'Drills, pédagogie et progression pour apprendre le Hi-Lo sur mobile.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                startup.isLoading
                    ? const CircularProgressIndicator()
                    : const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
