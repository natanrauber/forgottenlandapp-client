import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forgottenland/core/theme_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    ThemePreference.mode.value = ThemeMode.system;
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('defaults to system when nothing is stored', () async {
    await ThemePreference.load();
    expect(ThemePreference.current, ThemeMode.system);
  });

  test('parses stored values, invalid falls back to system', () {
    expect(ThemePreference.parse('light'), ThemeMode.light);
    expect(ThemePreference.parse('dark'), ThemeMode.dark);
    expect(ThemePreference.parse('system'), ThemeMode.system);
    expect(ThemePreference.parse('bogus'), ThemeMode.system);
    expect(ThemePreference.parse(null), ThemeMode.system);
  });

  test('loads the persisted choice', () async {
    SharedPreferences.setMockInitialValues(
      <String, Object>{ThemePreference.storageKey: 'dark'},
    );
    await ThemePreference.load();
    expect(ThemePreference.current, ThemeMode.dark);
  });

  test('cycle goes system -> light -> dark -> system and persists', () async {
    expect(await ThemePreference.cycle(), ThemeMode.light);
    expect(await ThemePreference.cycle(), ThemeMode.dark);
    expect(await ThemePreference.cycle(), ThemeMode.system);

    await ThemePreference.cycle();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ThemePreference.storageKey), 'light');
  });

  test('labels name current/next mode and analytics label', () {
    expect(ThemePreference.currentLabel, 'System');
    expect(ThemePreference.nextLabel, 'Light');
    expect(
      ThemePreference.analyticsLabelFor(ThemeMode.dark),
      'header_theme_dark',
    );
  });
}
