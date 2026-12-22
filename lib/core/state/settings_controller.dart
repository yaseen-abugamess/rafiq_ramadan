import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/arabic.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs) {
    _themeMode = ThemeMode.values[_prefs.getInt('themeMode') ?? 0];
    _fontSize = _prefs.getDouble('fontSize') ?? 24;
    _lastPage = _prefs.getInt('lastPage') ?? 1;
    _bookmarks = (_prefs.getStringList('bookmarks') ?? []).map(int.parse).toSet();
    _hijriOffset = _prefs.getInt('hijriOffset') ?? 0;
    _language = _prefs.getString('language');
    _applyLocale();
  }

  static const supportedLanguages = ['ar', 'en', 'ur'];

  final SharedPreferences _prefs;

  late ThemeMode _themeMode;
  late double _fontSize;
  late int _lastPage;
  late Set<int> _bookmarks;
  late int _hijriOffset;
  String? _language;
  Locale _locale = const Locale('ar');

  ThemeMode get themeMode => _themeMode;
  double get fontSize => _fontSize;
  int get lastPage => _lastPage;
  Set<int> get bookmarks => _bookmarks;
  int get hijriOffset => _hijriOffset;

  /// The chosen language code, or null to follow the device.
  String? get language => _language;
  Locale get locale => _locale;

  void setLanguage(String? code) {
    _language = code;
    code == null ? _prefs.remove('language') : _prefs.setString('language', code);
    _applyLocale();
    notifyListeners();
  }

  /// Called when the device language changes while the app is running.
  void systemLocalesChanged() {
    if (_language != null) return;
    final before = _locale;
    _applyLocale();
    if (_locale != before) notifyListeners();
  }

  void _applyLocale() {
    _locale = Locale(_language ?? _deviceLanguage());
    AppLang.locale = _locale;
  }

  /// The device's first supported language (Arabic, English or Urdu), else English.
  static String _deviceLanguage() {
    for (final l in PlatformDispatcher.instance.locales) {
      if (supportedLanguages.contains(l.languageCode)) return l.languageCode;
    }
    return 'en';
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    _prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  void setFontSize(double size) {
    _fontSize = size.clamp(18, 40);
    _prefs.setDouble('fontSize', _fontSize);
    notifyListeners();
  }

  void setLastPage(int page) {
    if (page == _lastPage) return;
    _lastPage = page;
    _prefs.setInt('lastPage', page);
    notifyListeners();
  }

  void toggleBookmark(int page) {
    _bookmarks.contains(page) ? _bookmarks.remove(page) : _bookmarks.add(page);
    _prefs.setStringList('bookmarks', _bookmarks.map((e) => '$e').toList());
    notifyListeners();
  }

  void setHijriOffset(int offset) {
    _hijriOffset = offset.clamp(-2, 2);
    _prefs.setInt('hijriOffset', _hijriOffset);
    notifyListeners();
  }
}
