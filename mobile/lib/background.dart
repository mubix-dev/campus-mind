import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'models.dart';
import 'services/phone_data_service.dart';
import 'services/reminder_service.dart';

@pragma('vm:entry-point')
Future<void> onNotificationAnswer(NotificationResponse response) async {
  DartPluginRegistrant.ensureInitialized();
  final reminders = ReminderService();
  final answer = response.input?.trim() ?? '';

  final index = dailyQuestions.indexWhere((question) => question.id == response.actionId);
  if (index == -1) return;
  final question = dailyQuestions[index];

  if (question.valueOf(answer) == null) return reminders.ask(question);
  await SharedPreferencesAsync().setString(question.id, answer);

  if (index < dailyQuestions.length - 1) return reminders.ask(dailyQuestions[index + 1]);

  await reminders.showMessage('Calculating…', 'Reading your day from the phone.');
  await Workmanager()
      .registerOneOffTask('daily_check', 'daily_check', existingWorkPolicy: ExistingWorkPolicy.replace);
}

@pragma('vm:entry-point')
void runBackgroundJob() {
  Workmanager().executeTask((task, data) async {
    DartPluginRegistrant.ensureInitialized();
    final prefs = SharedPreferencesAsync();
    final now = DateTime.now();
    final day = await PhoneDataService().read(now.subtract(const Duration(hours: 24)), now);

    var text = 'Social ${day.socialHours?.toStringAsFixed(1) ?? '?'} h · Unlocks ${day.unlocks ?? '?'}';
    for (final question in dailyQuestions) {
      text += ' · ${question.id} ${await prefs.getString(question.id)}';
    }
    await ReminderService().showMessage('Your last 24 hours', text);
    return true;
  });
}
