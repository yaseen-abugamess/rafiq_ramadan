import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs) {
    _themeMode = ThemeMode.values[_prefs.getInt('themeMode') ?? 0];
    _fontSize = _prefs.getDouble('fontSize') ?? 24;
    _lastPage = _prefs.getInt('lastPage') ?? 1;
    _bookmarks = (_prefs.getStringList('bookmarks') ?? []).map(int.parse).toSet();
    _hijriOffset = _prefs.getInt('hijriOffset') ?? 0;
  }

  final SharedPreferences _prefs;

  late ThemeMode _themeMode;
  late double _fontSize;
  late int _lastPage;
  late Set<int> _bookmarks;
  late int _hijriOffset;

  ThemeMode get themeMode => _themeMode;
  double get fontSize => _fontSize;
  int get lastPage => _lastPage;
  Set<int> get bookmarks => _bookmarks;
  int get hijriOffset => _hijriOffset;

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
