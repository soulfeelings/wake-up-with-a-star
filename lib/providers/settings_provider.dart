import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Settings Model
class AppSettings {
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final int defaultSnoozeMinutes;
  final bool vibrationEnabled;
  final String language;

  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.notificationsEnabled = true,
    this.defaultSnoozeMinutes = 5,
    this.vibrationEnabled = true,
    this.language = 'ru',
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    int? defaultSnoozeMinutes,
    bool? vibrationEnabled,
    String? language,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      language: language ?? this.language,
    );
  }
}

// Settings Notifier
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(const AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    final themeModeIndex = prefs.getInt('themeMode') ?? ThemeMode.dark.index;
    final notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    final defaultSnoozeMinutes = prefs.getInt('defaultSnoozeMinutes') ?? 5;
    final vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
    final language = prefs.getString('language') ?? 'ru';

    state = AppSettings(
      themeMode: ThemeMode.values[themeModeIndex],
      notificationsEnabled: notificationsEnabled,
      defaultSnoozeMinutes: defaultSnoozeMinutes,
      vibrationEnabled: vibrationEnabled,
      language: language,
    );
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', themeMode.index);
    state = state.copyWith(themeMode: themeMode);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', enabled);
    state = state.copyWith(notificationsEnabled: enabled);
  }

  Future<void> setDefaultSnoozeMinutes(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('defaultSnoozeMinutes', minutes);
    state = state.copyWith(defaultSnoozeMinutes: minutes);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibrationEnabled', enabled);
    state = state.copyWith(vibrationEnabled: enabled);
  }

  Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language);
    state = state.copyWith(language: language);
  }
}

// Settings Provider
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

// Theme Mode Provider
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(settingsProvider).themeMode;
});
