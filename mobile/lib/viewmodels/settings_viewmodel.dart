import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../services/reminder_service.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this.reminders);
  final ReminderService reminders;
  final prefs = SharedPreferencesAsync();

  ThemeMode themeMode = ThemeMode.system;
  TimeOfDay? dailyTime;

  Future<void> load() async {
    await reminders.init();
    final theme = await prefs.getString('theme_mode');
    if (theme == 'light') themeMode = ThemeMode.light;
    if (theme == 'dark') themeMode = ThemeMode.dark;

    final time = await prefs.getString('daily_time');
    if (time != null) {
      final parts = time.split(':');
      dailyTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      await reminders.scheduleDaily(dailyTime!);
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await prefs.setString('theme_mode', mode.name);
  }

  Future<bool> setDailyTime(TimeOfDay time) async {
    final allowed = await reminders.askPermission();
    await prefs.setString('daily_time', '${time.hour}:${time.minute}');
    await reminders.scheduleDaily(time);
    dailyTime = time;
    notifyListeners();
    return allowed;
  }

  Future<void> clearDaily() async {
    await reminders.stopDaily();
    for (final key in ['daily_time', 'last_day', 'social', 'unlocks']) {
      await prefs.remove(key);
    }
    for (final question in dailyQuestions) {
      await prefs.remove(question.id);
    }
    dailyTime = null;
    notifyListeners();
  }
}
