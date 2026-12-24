import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import '../background.dart';
import '../models.dart';

class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _oldWeeklyId = 1;
  static const _dailyId = 2;

  Future<void> init() async {
    await Workmanager().initialize(runBackgroundJob);
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveBackgroundNotificationResponse: onNotificationAnswer,
    );
  }

  Future<bool> askPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<void> scheduleDaily(TimeOfDay time) async {
    final question = dailyQuestions.first;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    await _plugin.cancel(id: _oldWeeklyId);
    await _plugin.cancel(id: _dailyId);
    await _plugin.zonedSchedule(
      id: _dailyId,
      title: question.text,
      body: _hint(question),
      scheduledDate: tz.TZDateTime.from(_next(time.hour, time.minute), tz.UTC),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: _details(question),
    );
    await Workmanager().registerPeriodicTask(
      estimateJob,
      estimateJob,
      frequency: const Duration(hours: 24),
      initialDelay: _next(time.hour + 2, time.minute).difference(DateTime.now()),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
    );
  }

  Future<void> stopDaily() async {
    await _plugin.cancel(id: _dailyId);
    await Workmanager().cancelAll();
  }

  DateTime _next(int hour, int minute) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, hour % 24, minute);
    return today.isAfter(now) ? today : today.add(const Duration(days: 1));
  }

  Future<void> ask(DailyQuestion question) {
    return _plugin.show(
      id: _dailyId,
      title: question.text,
      body: _hint(question),
      notificationDetails: _details(question),
    );
  }

  Future<void> showMessage(String title, String body, {bool private = false}) {
    return _plugin.show(
      id: _dailyId,
      title: title,
      body: body,
      notificationDetails: _details(null, private: private),
    );
  }

  Future<void> showScore(DailyLog log, double? change) {
    var text = log.coach == null ? 'Tap to see your day.' : 'Your mission: ${log.coach!.mission}';
    if (change != null) text = '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} since last time. $text';
    if (log.band == 'at_risk') text = 'It looks like a hard day. Support is one tap away.';
    return showMessage("Today's score: ${log.score.toStringAsFixed(1)} / 10", text, private: true);
  }

  String _hint(DailyQuestion question) {
    return question.canType ? 'Tap an answer, or type the hours, like 1.5.' : 'Tap an answer.';
  }

  NotificationDetails _details(DailyQuestion? question, {bool private = false}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_check',
        'Daily check',
        importance: Importance.high,
        priority: Priority.high,
        visibility: private ? NotificationVisibility.secret : NotificationVisibility.private,
        styleInformation: const BigTextStyleInformation(''),
        actions: [
          if (question != null)
            AndroidNotificationAction(
              question.id,
              question.canType ? 'Type hours' : 'Answer',
              cancelNotification: false,
              inputs: [
                AndroidNotificationActionInput(
                  choices: question.choices.keys.toList(),
                  allowFreeFormInput: question.canType,
                  label: question.canType ? 'Hours, like 1.5' : 'Answer',
                ),
              ],
            ),
        ],
      ),
    );
  }
}
