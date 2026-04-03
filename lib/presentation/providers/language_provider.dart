import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../core/services/speech_service.dart';

const _kLocaleKey = 'voicespell_locale';
const _kDefaultLocale = 'en_US';

/// Manages the user's selected STT locale, persisted in SharedPreferences.
class LanguageProvider extends ChangeNotifier {
  String _selectedLocaleId = _kDefaultLocale;
  List<stt.LocaleName> _availableLocales = [];
  bool _loaded = false;

  String get selectedLocaleId => _selectedLocaleId;
  List<stt.LocaleName> get availableLocales => _availableLocales;
  bool get loaded => _loaded;

  /// Loads saved locale preference and fetches device locales.
  Future<void> load() async {
    if (_loaded) return;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLocaleKey);

    // Fetch available locales from device STT engine.
    final locales = await SpeechService.instance.availableLocales();
    _availableLocales = locales;

    if (saved != null && locales.any((l) => l.localeId == saved)) {
      _selectedLocaleId = saved;
    } else {
      // Default to en_US if available, else first locale, else fallback string.
      final hasEnUs = locales.any((l) => l.localeId == _kDefaultLocale);
      if (hasEnUs) {
        _selectedLocaleId = _kDefaultLocale;
      } else if (locales.isNotEmpty) {
        _selectedLocaleId = locales.first.localeId;
      } else {
        _selectedLocaleId = _kDefaultLocale;
      }
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> setLocale(String localeId) async {
    if (_selectedLocaleId == localeId) return;
    _selectedLocaleId = localeId;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, localeId);
  }
}
