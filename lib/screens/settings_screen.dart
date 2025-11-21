import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        children: [
          // Appearance Section
          _buildSectionHeader(context, 'Внешний вид'),
          _buildThemeTile(context, settings, settingsNotifier),
          const Divider(height: 1),

          // Notifications Section
          _buildSectionHeader(context, 'Уведомления'),
          _buildSwitchTile(
            context,
            title: 'Уведомления',
            subtitle: 'Получать уведомления о будильниках',
            icon: Icons.notifications_outlined,
            value: settings.notificationsEnabled,
            onChanged: (value) => settingsNotifier.setNotificationsEnabled(value),
          ),
          _buildSwitchTile(
            context,
            title: 'Вибрация',
            subtitle: 'Вибрация при срабатывании будильника',
            icon: Icons.vibration,
            value: settings.vibrationEnabled,
            onChanged: (value) => settingsNotifier.setVibrationEnabled(value),
          ),
          const Divider(height: 1),

          // Alarm Settings Section
          _buildSectionHeader(context, 'Будильники'),
          _buildSnoozeTile(context, settings, settingsNotifier),
          const Divider(height: 1),

          // Language Section
          _buildSectionHeader(context, 'Язык'),
          _buildLanguageTile(context, settings, settingsNotifier),
          const Divider(height: 1),

          // About Section
          _buildSectionHeader(context, 'О приложении'),
          _buildTile(
            context,
            title: 'Версия',
            subtitle: '1.0.0',
            icon: Icons.info_outline,
            onTap: () {},
          ),
          _buildTile(
            context,
            title: 'Лицензии',
            subtitle: 'Открытые лицензии',
            icon: Icons.description_outlined,
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'Celebrity Alarm',
                applicationVersion: '1.0.0',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildThemeTile(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier settingsNotifier,
  ) {
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: const Text('Тема'),
      subtitle: Text(_getThemeName(settings.themeMode)),
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Выберите тему'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('Светлая'),
                  value: ThemeMode.light,
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Тёмная'),
                  value: ThemeMode.dark,
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Системная'),
                  value: ThemeMode.system,
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setThemeMode(value);
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSnoozeTile(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier settingsNotifier,
  ) {
    return ListTile(
      leading: const Icon(Icons.snooze),
      title: const Text('Отложить будильник'),
      subtitle: Text('${settings.defaultSnoozeMinutes} минут'),
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Время повтора'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [5, 10, 15, 20, 30].map((minutes) {
                return RadioListTile<int>(
                  title: Text('$minutes минут'),
                  value: minutes,
                  groupValue: settings.defaultSnoozeMinutes,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setDefaultSnoozeMinutes(value);
                      Navigator.pop(context);
                    }
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    AppSettings settings,
    SettingsNotifier settingsNotifier,
  ) {
    return ListTile(
      leading: const Icon(Icons.language),
      title: const Text('Язык'),
      subtitle: Text(_getLanguageName(settings.language)),
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Выберите язык'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Text('Русский'),
                  value: 'ru',
                  groupValue: settings.language,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setLanguage(value);
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<String>(
                  title: const Text('English'),
                  value: 'en',
                  groupValue: settings.language,
                  onChanged: (value) {
                    if (value != null) {
                      settingsNotifier.setLanguage(value);
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Светлая';
      case ThemeMode.dark:
        return 'Тёмная';
      case ThemeMode.system:
        return 'Системная';
    }
  }

  String _getLanguageName(String lang) {
    switch (lang) {
      case 'ru':
        return 'Русский';
      case 'en':
        return 'English';
      default:
        return 'Русский';
    }
  }
}
