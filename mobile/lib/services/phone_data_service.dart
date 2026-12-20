import 'package:usage_stats/usage_stats.dart';

const socialApps = {
  'com.instagram.android': 'Instagram',
  'com.zhiliaoapp.musically': 'TikTok',
  'com.ss.android.ugc.trill': 'TikTok',
  'com.facebook.katana': 'Facebook',
  'com.facebook.lite': 'Facebook',
  'com.facebook.orca': 'Messenger',
  'com.whatsapp': 'WhatsApp',
  'com.whatsapp.w4b': 'WhatsApp',
  'com.google.android.youtube': 'YouTube',
  'com.snapchat.android': 'Snapchat',
  'com.twitter.android': 'Twitter',
  'com.linkedin.android': 'LinkedIn',
  'org.telegram.messenger': 'Telegram',
  'com.reddit.frontpage': 'Reddit',
  'com.discord': 'Discord',
  'com.pinterest': 'Pinterest',
};

class PhoneDay {
  Map<String, Duration> apps = {};
  int? unlocks;

  double? get socialHours {
    if (unlocks == null) return null;
    var minutes = 0;
    for (final time in apps.values) {
      minutes += time.inMinutes;
    }
    return (minutes / 6).round() / 10;
  }
}

class PhoneDataService {
  static const _appOpened = 1;
  static const _appClosed = 2;
  static const _screenOff = 16;
  static const _unlocked = 18;
  static const _shutdown = 26;

  Future<bool> hasUsageAccess() async => await UsageStats.checkUsagePermission() ?? false;

  Future<void> askUsageAccess() => UsageStats.openUsageAccessSettings();

  Future<PhoneDay> read(DateTime from, DateTime to) async {
    final day = PhoneDay();
    if (!await hasUsageAccess()) return day;
    final events = await UsageStats.queryEvents(from, to);
    if (events.isEmpty) return day;

    day.unlocks = events.where((event) => event.eventTypeValue == _unlocked).length;
    day.apps = _socialTime(events, to);
    return day;
  }

  Map<String, Duration> _socialTime(List<EventUsageInfo> events, DateTime to) {
    final total = <String, Duration>{};
    EventUsageInfo? open;

    void closeApp(DateTime end) {
      final name = socialApps[open?.packageName];
      if (name != null) total[name] = (total[name] ?? Duration.zero) + end.difference(open!.timeStampDate!);
      open = null;
    }

    for (final event in events) {
      final type = event.eventTypeValue;
      final sameScreen = event.packageName == open?.packageName && event.className == open?.className;

      if (type == _appOpened) {
        closeApp(event.timeStampDate!);
        open = event;
      } else if (type == _screenOff || type == _shutdown || (type == _appClosed && sameScreen)) {
        closeApp(event.timeStampDate!);
      }
    }
    closeApp(to);
    return total;
  }
}
