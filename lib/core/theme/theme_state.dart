import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` once `SharedPreferences.getInstance()` resolves.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

/// One shared theme for every role - mirrors `ThemeContext.tsx` exactly: an explicit choice
/// persisted under the same `katkat-theme` key, falling back to the OS's `prefers-color-scheme`
/// (Flutter's [ThemeMode.system]) until the user makes that choice.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  static const _storageKey = 'katkat-theme';
  final SharedPreferences _prefs;

  ThemeModeNotifier(this._prefs) : super(_readStored(_prefs) ?? ThemeMode.system);

  static ThemeMode? _readStored(SharedPreferences prefs) {
    switch (prefs.getString(_storageKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return null;
    }
  }

  void toggleTheme() {
    final isCurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system && PlatformDispatcher.instance.platformBrightness == Brightness.dark);
    final next = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setString(_storageKey, next == ThemeMode.dark ? 'dark' : 'light');
    state = next;
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(sharedPreferencesProvider));
});
