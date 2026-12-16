import 'package:flutter_local_notifications/flutter_local_notifications.dart';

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

  Future<bool> turnOn() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final allowed = await android?.requestNotificationsPermission() ?? true;
    if (!allowed) return false;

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
}
