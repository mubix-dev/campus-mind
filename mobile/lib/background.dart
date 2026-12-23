import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'models.dart';
import 'services/api_service.dart';
import 'services/daily_check_service.dart';
import 'services/phone_data_service.dart';
import 'services/reminder_service.dart';

const answeredJob = 'daily_check';
const estimateJob = 'daily_estimate';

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

  await reminders.showMessage('Calculating your score…', 'It appears here in a moment. This needs internet.');
  await Workmanager().registerOneOffTask(
    answeredJob,
    answeredJob,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingWorkPolicy.replace,
  );
}

@pragma('vm:entry-point')
void runBackgroundJob() {
  Workmanager().executeTask((job, data) async {
    DartPluginRegistrant.ensureInitialized();
    final api = ApiService();
    final reminders = ReminderService();
    final dailyCheck = DailyCheckService(api, PhoneDataService());

    final estimated = job == estimateJob;
    final end = await dailyCheck.lastCheckTime();
    if (estimated && await dailyCheck.isDone(end)) return true;

    try {
      final saved = await dailyCheck.send(end, estimated: estimated);
      if (saved != null) {
        var log = saved;
        try {
          log = await api.getCoach(saved.id);
        } catch (_) {}
        final logs = await api.getDailyLogs();
        await reminders.showScore(log, logs.length < 2 ? null : logs[0].score - logs[1].score);
      } else if (!estimated) {
        await reminders.showMessage('One more step', 'Open CampusMind to finish your daily check.');
      }
      return true;
    } on DioException catch (e) {
      final code = e.response?.statusCode ?? 500;
      if (code >= 500) return false;
      await reminders.showMessage(
        "Couldn't get your score",
        code == 401 ? 'Open CampusMind and log in again.' : 'Open CampusMind to finish your daily check.',
      );
      return true;
    }
  });
}
