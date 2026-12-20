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

  DailyLog? get latest => logs.isEmpty ? null : logs.first;

  bool get checkedToday => latest != null && timeAgo(latest!.date) == 'today';

  double? get changeFromLast => logs.length < 2 ? null : logs[0].score - logs[1].score;

  double get averageScore {
    if (logs.isEmpty) return 0;
    var total = 0.0;
    for (final log in logs) {
      total += log.score;
    }
    return total / logs.length;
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
