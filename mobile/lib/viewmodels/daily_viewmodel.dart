import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';
import '../services/phone_data_service.dart';

class DailyViewModel extends ChangeNotifier {
  DailyViewModel(this.api, this.phone);
  final ApiService api;
  final PhoneDataService phone;

  List<DailyLog> logs = [];
  bool loaded = false;
  String? error;
  bool usageAccess = true;
  final coachLoading = <int>{};

  DailyLog? get latest => logs.isEmpty ? null : logs.first;

  bool get checkedToday => latest != null && timeAgo(latest!.date) == 'today';

  double? get changeFromLast => logs.length < 2 ? null : logs[0].score - logs[1].score;

  double? get weekAverage {
    final week = [for (final log in logs) if (DateTime.now().difference(log.date).inDays < 7) log.score];
    if (week.isEmpty) return null;
    return week.reduce((a, b) => a + b) / week.length;
  }

  int get streak {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, checkedToday ? now.day : now.day - 1);
    var count = 0;
    for (final log in logs) {
      if (log.date.isBefore(day)) break;
      if (log.date == day) {
        count++;
        day = DateTime(day.year, day.month, day.day - 1);
      }
    }
    return count;
  }

  Future<void> loadCoach(DailyLog log) async {
    if (log.coach != null || coachLoading.contains(log.id)) return;
    coachLoading.add(log.id);
    notifyListeners();
    try {
      final updated = await api.getCoach(log.id);
      logs = [for (final item in logs) item.id == updated.id ? updated : item];
    } catch (_) {}
    coachLoading.remove(log.id);
    notifyListeners();
  }

  Future<void> load() async {
    usageAccess = await phone.hasUsageAccess();
    try {
      logs = await api.getDailyLogs();
      error = null;
    } catch (e) {
      error = errorMessage(e);
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> checkUsageAccess() async {
    usageAccess = await phone.hasUsageAccess();
    notifyListeners();
  }

  Future<void> askUsageAccess() => phone.askUsageAccess();

  void clear() {
    logs = [];
    loaded = false;
    error = null;
    notifyListeners();
  }
}
