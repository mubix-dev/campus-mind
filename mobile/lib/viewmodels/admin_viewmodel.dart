import 'package:flutter/material.dart';

import '../services/api_service.dart';

class AdminViewModel extends ChangeNotifier {
  AdminViewModel(this.api);
  final ApiService api;

  Map<String, dynamic>? stats;
  String? error;

  Future<void> load() async {
    try {
      stats = await api.getAdminStats();
      error = null;
    } catch (e) {
      error = errorMessage(e);
    }
    notifyListeners();
  }
}
