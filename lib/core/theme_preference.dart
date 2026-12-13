import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted theme choice for the app bar toggle.
///
/// Default is [ThemeMode.system]; tapping the toggle cycles
/// system -> light -> dark -> system. The choice is stored in
/// SharedPreferences (localStorage on web) and loaded before
/// `runApp` so the first frame already uses it (no theme flash).
class ThemePreference {
  ThemePreference._();

  static const String storageKey = 'theme_mode';

  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  static ThemeMode get current => mode.value;

  /// Next mode in the toggle cycle.
  static ThemeMode get next => switch (mode.value) {
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      };

  static String labelFor(ThemeMode value) => switch (value) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  static String get currentLabel => labelFor(mode.value);
  static String get nextLabel => labelFor(next);

  /// Analytics label for a switch to [value], e.g. `header_theme_dark`.
  static String analyticsLabelFor(ThemeMode value) =>
      'header_theme_${value.name}';

  static ThemeMode parse(String? stored) => switch (stored) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  /// Loads the persisted choice. Missing/invalid values (and any
  /// storage failure) fall back to [ThemeMode.system].
  static Future<void> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      mode.value = parse(prefs.getString(storageKey));
    } catch (_) {
      mode.value = ThemeMode.system;
    }
  }

  /// Advances the cycle, applies it immediately, and persists it.
  /// Returns the new mode. Persistence failures do not block the
  /// in-session switch.
  static Future<ThemeMode> cycle() async {
    final ThemeMode value = next;
    mode.value = value;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, value.name);
    } catch (_) {
      // Keep the applied theme for this session.
    }
    return value;
  }
}
