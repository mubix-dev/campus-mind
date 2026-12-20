import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import '../background.dart';
import '../models.dart';

class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _reminderId = 1;
  static const _dailyId = 2;

  Future<void> init() async {
    await Workmanager().initialize(runBackgroundJob);
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveBackgroundNotificationResponse: onNotificationAnswer,
    );
  }

  Future<bool> askPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  Future<bool> turnOn() async {
    if (!await askPermission()) return false;

    await _plugin.periodicallyShow(
      id: _reminderId,
      title: 'Time for your weekly check-in',
      body: '12 questions · about 2 minutes. See how your week went.',
      repeatInterval: RepeatInterval.weekly,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('weekly_reminder', 'Weekly check-in reminder'),
      ),
    );
    return true;
  }

  Future<void> turnOff() => _plugin.cancel(id: _reminderId);

  Future<void> scheduleDaily(TimeOfDay time) async {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (next.isBefore(now)) next = next.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      id: _dailyId,
      title: dailyQuestions.first.text,
      body: _hint(dailyQuestions.first),
      scheduledDate: tz.TZDateTime.from(next, tz.UTC),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: _details(dailyQuestions.first),
    );
  }

  Future<void> ask(DailyQuestion question) {
    return _plugin.show(
      id: _dailyId,
      title: question.text,
      body: _hint(question),
      notificationDetails: _details(question),
    );
  }

  Future<void> showMessage(String title, String body) {
    return _plugin.show(id: _dailyId, title: title, body: body, notificationDetails: _details(null));
  }

  String _hint(DailyQuestion question) {
    return question.canType ? 'Tap an answer, or type the hours, like 1.5.' : 'Tap an answer.';
  }

  NotificationDetails _details(DailyQuestion? question) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_check',
        'Daily check',
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.private,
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
                  label: 'Hours, like 1.5',
                ),
              ],
            ),
        ],
      ),
    );
  }
}
