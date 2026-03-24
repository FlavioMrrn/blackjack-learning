import '../../domain/entities/user_stats.dart';

class PreferencesService {
  const PreferencesService();

  AppSettings toggleTheme(AppSettings settings, AppThemeMode mode) {
    return settings.copyWith(themeMode: mode);
  }

  AppSettings toggleSound(AppSettings settings, bool enabled) {
    return settings.copyWith(soundEnabled: enabled);
  }

  AppSettings toggleVibration(AppSettings settings, bool enabled) {
    return settings.copyWith(vibrationEnabled: enabled);
  }

  AppSettings setLanguage(AppSettings settings, AppLanguage language) {
    return settings.copyWith(language: language);
  }
}
