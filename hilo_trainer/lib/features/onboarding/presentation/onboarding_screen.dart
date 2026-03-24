import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/user_stats.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<_OnboardingPageData> pages = <_OnboardingPageData>[
      const _OnboardingPageData(
        title: 'Comprendre vite',
        text: 'Apprends les valeurs Hi-Lo, le running count et le true count avec un parcours guidé.',
        icon: Icons.school_outlined,
      ),
      const _OnboardingPageData(
        title: 'Pratiquer souvent',
        text: 'Enchaîne drills flash, séquences et simulation de sabot dans un format mobile-first.',
        icon: Icons.flash_on_outlined,
      ),
      const _OnboardingPageData(
        title: 'Mesurer tes progrès',
        text: 'XP, niveau, badges, streak quotidien et points faibles pour progresser avec méthode.',
        icon: Icons.bar_chart_outlined,
      ),
    ];
    final bool isLast = _index == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (int value) => setState(() => _index = value),
                  itemBuilder: (BuildContext context, int index) {
                    final _OnboardingPageData page = pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 48,
                          child: Icon(page.icon, size: 40),
                        ),
                        const SizedBox(height: 24),
                        Text(page.title, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 12),
                        Text(page.text, textAlign: TextAlign.center),
                      ],
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(AppConstants.disclaimer),
              ),
              const SizedBox(height: 16),
              Row(
                children: List<Widget>.generate(
                  pages.length,
                  (int index) => Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 6,
                      decoration: BoxDecoration(
                        color: index == _index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!isLast) {
                    await _controller.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                    return;
                  }
                  await ref.read(settingsProvider.notifier).saveSettings(
                        (AppSettings current) => current.copyWith(
                          onboardingSeen: true,
                          disclaimerAccepted: true,
                        ),
                      );
                  if (mounted) {
                    context.go('/home');
                  }
                },
                child: Text(isLast ? 'Entrer dans l’app' : 'Suivant'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;
}
