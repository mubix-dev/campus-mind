import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

class CheckInViewModel extends ChangeNotifier {
  CheckInViewModel(this.api);
  final ApiService api;

  int age = 20;
  String? gender;
  String country = 'Pakistan';
  String academicLevel = 'Undergraduate';
  String platform = 'Instagram';
  String purpose = 'Entertainment';
  double usageHours = 4;
  double dailyUnlocks = 100;
  double studyHours = 3;
  double activityHours = 1;
  double sleepHours = 7;
  String? stressLevel;

  bool isLoading = false;
  String? error;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  String? validate() {
    if (gender == null) return 'Please select your gender';
    if (stressLevel == null) return 'Please select your stress level';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'age': age,
        'gender': gender,
        'country': country,
        'academic_level': academicLevel,
        'most_used_platform': platform,
        'purpose_of_use': purpose,
        'avg_daily_usage_hours': usageHours,
        'daily_unlocks': dailyUnlocks.round(),
        'study_hours': studyHours,
        'physical_activity_hours': activityHours,
        'sleep_hours_per_night': sleepHours,
        'stress_level': stressLevel,
      };

  Future<Assessment?> submit() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      return await api.createAssessment(toJson());
    } catch (e) {
      error = errorMessage(e);
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
