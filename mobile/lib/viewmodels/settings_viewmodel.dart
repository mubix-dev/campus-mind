import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/reminder_service.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this.reminders);
  final ReminderService reminders;

  ThemeMode themeMode = ThemeMode.system;
  bool weeklyReminder = false;

  Future<void> load() async {
    await reminders.init();
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('theme_mode');
    if (saved == 'light') themeMode = ThemeMode.light;
    if (saved == 'dark') themeMode = ThemeMode.dark;
    weeklyReminder = prefs.getBool('weekly_reminder') ?? false;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode.name);
  }

  Future<bool> setWeeklyReminder(bool on) async {
    if (on) {
      final allowed = await reminders.turnOn();
      if (!allowed) return false;
    } else {
      await reminders.turnOff();
    }
    weeklyReminder = on;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('weekly_reminder', on);
    return true;
  }
}
