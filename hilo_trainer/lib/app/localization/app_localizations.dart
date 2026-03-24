import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
  ];

  static const List<LocalizationsDelegate<dynamic>> delegates =
      <LocalizationsDelegate<dynamic>>[
    _AppLocalizationsDelegate(),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const Map<String, Map<String, String>> _values = <String, Map<String, String>>{
    'fr': <String, String>{
      'appName': 'Hi-Lo Trainer',
      'home': 'Accueil',
      'learn': 'Apprendre',
      'training': 'S’entraîner',
      'shoe': 'Chaussure',
      'stats': 'Statistiques',
      'settings': 'Paramètres',
      'start': 'Commencer',
      'continue': 'Continuer',
      'finish': 'Terminer',
      'back': 'Retour',
    },
    'en': <String, String>{
      'appName': 'Hi-Lo Trainer',
      'home': 'Home',
      'learn': 'Learn',
      'training': 'Train',
      'shoe': 'Shoe',
      'stats': 'Stats',
      'settings': 'Settings',
      'start': 'Start',
      'continue': 'Continue',
      'finish': 'Finish',
      'back': 'Back',
    },
  };

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    return localizations ?? AppLocalizations(const Locale('fr'));
  }

  String get appName => _text('appName');
  String get home => _text('home');
  String get learn => _text('learn');
  String get training => _text('training');
  String get shoe => _text('shoe');
  String get stats => _text('stats');
  String get settings => _text('settings');
  String get start => _text('start');
  String get continueLabel => _text('continue');
  String get finish => _text('finish');
  String get back => _text('back');

  String _text(String key) => _values[locale.languageCode]?[key] ?? _values['fr']![key]!;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((Locale item) => item.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
