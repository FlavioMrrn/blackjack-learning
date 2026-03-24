import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_providers.dart';
import '../../../domain/entities/user_stats.dart';
import '../../../shared/widgets/info_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings =
        ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        InfoCard(
          title: 'Préférences',
          child: Column(
            children: <Widget>[
              DropdownButtonFormField<AppThemeMode>(
                value: settings.themeMode,
                decoration: const InputDecoration(labelText: 'Thème'),
                items: const <DropdownMenuItem<AppThemeMode>>[
                  DropdownMenuItem(value: AppThemeMode.system, child: Text('Système')),
                  DropdownMenuItem(value: AppThemeMode.light, child: Text('Clair')),
                  DropdownMenuItem(value: AppThemeMode.dark, child: Text('Sombre')),
                ],
                onChanged: (AppThemeMode? value) {
                  ref.read(settingsProvider.notifier).saveSettings(
                        (AppSettings current) => current.copyWith(
                          themeMode: value ?? AppThemeMode.system,
                        ),
                      );
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AppLanguage>(
                value: settings.language,
                decoration: const InputDecoration(labelText: 'Langue'),
                items: const <DropdownMenuItem<AppLanguage>>[
                  DropdownMenuItem(value: AppLanguage.fr, child: Text('Français')),
                  DropdownMenuItem(value: AppLanguage.en, child: Text('English')),
                ],
                onChanged: (AppLanguage? value) {
                  ref.read(settingsProvider.notifier).saveSettings(
                        (AppSettings current) => current.copyWith(
                          language: value ?? AppLanguage.fr,
                        ),
                      );
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.soundEnabled,
                title: const Text('Sons'),
                onChanged: (bool value) => ref.read(settingsProvider.notifier).saveSettings(
                      (AppSettings current) => current.copyWith(soundEnabled: value),
                    ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.vibrationEnabled,
                title: const Text('Vibrations'),
                onChanged: (bool value) => ref.read(settingsProvider.notifier).saveSettings(
                      (AppSettings current) => current.copyWith(vibrationEnabled: value),
                    ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.showTips,
                title: const Text('Afficher les conseils'),
                onChanged: (bool value) => ref.read(settingsProvider.notifier).saveSettings(
                      (AppSettings current) => current.copyWith(showTips: value),
                    ),
              ),
              DropdownButtonFormField<ExperienceMode>(
                value: settings.experienceMode,
                decoration: const InputDecoration(labelText: 'Mode'),
                items: const <DropdownMenuItem<ExperienceMode>>[
                  DropdownMenuItem(value: ExperienceMode.beginner, child: Text('Débutant')),
                  DropdownMenuItem(value: ExperienceMode.expert, child: Text('Expert')),
                ],
                onChanged: (ExperienceMode? value) => ref.read(settingsProvider.notifier).saveSettings(
                      (AppSettings current) => current.copyWith(
                        experienceMode: value ?? ExperienceMode.beginner,
                      ),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InfoCard(
          title: 'Données',
          child: Column(
            children: <Widget>[
              OutlinedButton(
                onPressed: () => ref.read(userStatsProvider.notifier).reset(),
                child: const Text('Réinitialiser les statistiques'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => ref.read(settingsProvider.notifier).reset(),
                child: const Text('Réinitialiser la progression'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.push('/about'),
          child: const Text('À propos et disclaimer'),
        ),
      ],
    );
  }
}
