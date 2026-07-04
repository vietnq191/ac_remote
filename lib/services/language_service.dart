import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/translations.dart';
import '../l10n/vi_translations.dart';
import '../l10n/en_translations.dart';

class LanguageService extends ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  String _currentLanguage = 'vi'; // Default is Vietnamese
  String get currentLanguage => _currentLanguage;

  final Map<String, Translations> _languages = {
    'vi': ViTranslations(),
    'en': EnTranslations(),
  };

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? 'vi';
    notifyListeners();
  }

  Future<void> setLanguage(String langCode) async {
    if (!_languages.containsKey(langCode)) return;
    _currentLanguage = langCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
    notifyListeners();
  }

  String translate(String key) {
    return _languages[_currentLanguage]?.keys[key] ?? key;
  }
}
