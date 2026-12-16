import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

/// The 12 answers of the check-in form.
/// (It is shared by the whole app, so the form remembers your last answers.)
class CheckInViewModel extends ChangeNotifier {
  CheckInViewModel(this.api);
  final ApiService api;

  int age = 20;
  String? gender; // the user must choose
  String country = 'Pakistan';
  String academicLevel = 'Undergraduate';
  String platform = 'Instagram';
  String purpose = 'Entertainment';
  double usageHours = 4;
  double dailyUnlocks = 100;
  double studyHours = 3;
  double activityHours = 1;
  double sleepHours = 7;
  String? stressLevel; // the user must choose

  bool isLoading = false;
  String? error;

  /// Change any answer and refresh the screen, e.g. vm.update(() => vm.age = 21);
  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  /// Returns what's missing, or null when the form is complete.
  String? validate() {
    if (gender == null) return 'Please select your gender';
    if (stressLevel == null) return 'Please select your stress level';
    return null;
  }

  /// Exactly the 12 keys the backend expects.
  Map<String, dynamic> toJson() => {
        'age': age,
        'gender': gender,
        'country': country,
        'academic_level': academicLevel,
        'most_used_platform': platform,
        'purpose_of_use': purpose,
        'avg_daily_usage_hours': usageHours,
        'daily_unlocks': dailyUnlocks.round(), // must be a whole number
        'study_hours': studyHours,
        'physical_activity_hours': activityHours,
        'sleep_hours_per_night': sleepHours,
        'stress_level': stressLevel,
      };

  /// Sends the answers. Returns the scored check-in, or null if it failed (see [error]).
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
