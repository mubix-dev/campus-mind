import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../services/api_service.dart';
import '../services/daily_check_service.dart';

class CheckInViewModel extends ChangeNotifier {
  CheckInViewModel(this.dailyCheck);
  final DailyCheckService dailyCheck;

  String? stressLevel;
  double sleepHours = 7;
  double studyHours = 3;
  double activityHours = 1;
  double socialHours = 4;
  double unlocks = 100;

  bool isLoading = false;
  String? error;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  Future<DailyLog?> submit() async {
    if (stressLevel == null) {
      error = 'Please select your stress level';
      notifyListeners();
      return null;
    }
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final prefs = SharedPreferencesAsync();
      await prefs.setString('stress', stressLevel!);
      await prefs.setString('sleep', '$sleepHours');
      await prefs.setString('study', '$studyHours');
      await prefs.setString('activity', '$activityHours');
      await prefs.setDouble('social', socialHours);
      await prefs.setInt('unlocks', unlocks.round());
      return await dailyCheck.send(DateTime.now());
    } catch (e) {
      error = errorMessage(e);
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
