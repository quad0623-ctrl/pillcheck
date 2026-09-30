import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted UI language. `system` follows the device locale.
abstract final class LocalePrefs {
  static const storageKey = 'app_locale_v1';
  static const system = 'system';

  static const korean = 'ko';
  static const english = 'en';
  static const japanese = 'ja';
  static const chineseSimplified = 'zh_Hans';
  static const chineseTraditional = 'zh_Hant';

  static Future<String> loadTag() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(storageKey) ?? system;
  }

  static Future<void> saveTag(String tag) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, tag);
  }

  static Locale? localeForTag(String tag) {
    return switch (tag) {
      system => null,
      korean => const Locale('ko'),
      english => const Locale('en'),
      japanese => const Locale('ja'),
      chineseSimplified =>
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      chineseTraditional =>
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      _ => null,
    };
  }

  static String tagForLocale(Locale? locale) {
    if (locale == null) return system;
    if (locale.languageCode == 'ko') return korean;
    if (locale.languageCode == 'en') return english;
    if (locale.languageCode == 'ja') return japanese;
    if (locale.languageCode == 'zh') {
      if (locale.scriptCode == 'Hant') return chineseTraditional;
      if (locale.scriptCode == 'Hans') return chineseSimplified;
      return chineseSimplified;
    }
    return system;
  }
}

class AppLocaleController extends ChangeNotifier {
  String _tag = LocalePrefs.system;
  bool _loaded = false;

  bool get loaded => _loaded;
  String get tag => _tag;
  Locale? get locale => LocalePrefs.localeForTag(_tag);

  Future<void> load() async {
    _tag = await LocalePrefs.loadTag();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setTag(String tag) async {
    if (_tag == tag) return;
    _tag = tag;
    await LocalePrefs.saveTag(tag);
    notifyListeners();
  }
}
