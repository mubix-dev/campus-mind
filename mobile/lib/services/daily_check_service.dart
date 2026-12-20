import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import 'api_service.dart';
import 'phone_data_service.dart';

class DailyCheckService {
  DailyCheckService(this.api, this.phone);
  final ApiService api;
  final PhoneDataService phone;
  final prefs = SharedPreferencesAsync();

  Future<DateTime> lastCheckTime() async {
    final parts = (await prefs.getString('daily_time') ?? '21:00').split(':');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, int.parse(parts[0]), int.parse(parts[1]));
    return today.isAfter(now) ? today.subtract(const Duration(days: 1)) : today;
  }

  String dayOf(DateTime end) => DateFormat('yyyy-MM-dd').format(end.subtract(const Duration(hours: 4)));

  Future<bool> isDone(DateTime end) async => await prefs.getString('last_day') == dayOf(end);

  Future<DailyLog?> send(DateTime end, {bool estimated = false}) async {
    final phoneDay = await phone.read(end.subtract(const Duration(hours: 24)), end);
    final answers = <String, String>{};
    for (final question in dailyQuestions) {
      final answer = await prefs.getString(question.id);
      if (answer == null) return null;
      answers[question.id] = answer;
    }

    final social = phoneDay.socialHours ?? await prefs.getDouble('social');
    final unlocks = phoneDay.unlocks ?? await prefs.getInt('unlocks');
    if (social == null || unlocks == null) return null;

    double hours(String id) => dailyQuestions.firstWhere((question) => question.id == id).valueOf(answers[id]!)!;

    final log = await api.saveDailyLog({
      'date': dayOf(end),
      'avg_daily_usage_hours': social,
      'daily_unlocks': unlocks,
      'stress_level': answers['stress'],
      'sleep_hours_per_night': hours('sleep'),
      'study_hours': hours('study'),
      'physical_activity_hours': hours('activity'),
      'estimated': estimated,
    });
    await prefs.setString('last_day', dayOf(end));
    return log;
  }
}
