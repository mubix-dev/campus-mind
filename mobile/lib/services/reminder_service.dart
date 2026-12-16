import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The weekly "time for your check-in" notification (shown by the phone itself, no backend).
class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _reminderId = 1;

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  /// Asks for permission (Android 13+) and repeats the reminder every week.
  /// Returns false if the user didn't allow notifications.
  Future<bool> turnOn() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final allowed = await android?.requestNotificationsPermission() ?? true;
    if (!allowed) return false;

    await _plugin.periodicallyShow(
      id: _reminderId,
      title: 'Time for your weekly check-in',
      body: '12 questions · about 2 minutes. See how your week went.',
      repeatInterval: RepeatInterval.weekly,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // no special alarm permission needed
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails('weekly_reminder', 'Weekly check-in reminder'),
      ),
    );
    return true;
  }

  Future<void> turnOff() => _plugin.cancel(id: _reminderId);
}
