import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

class AssessmentViewModel extends ChangeNotifier {
  AssessmentViewModel(this.api);
  final ApiService api;

  List<Assessment> history = [];
  bool historyLoaded = false;
  String? historyError;

  Assessment? latestDetail;

  Assessment? get latest => history.isEmpty ? null : history.first;

  double? get changeFromLast => history.length < 2 ? null : history[0].score - history[1].score;

  double get averageScore {
    if (history.isEmpty) return 0;
    var total = 0.0;
    for (final item in history) {
      total += item.score;
    }
    return total / history.length;
  }

  Future<void> loadHistory() async {
    try {
      history = await api.getAssessments();
      latestDetail = history.isEmpty ? null : await api.getAssessment(history.first.id);
      historyError = null;
    } catch (e) {
      historyError = errorMessage(e);
    }
    historyLoaded = true;
    notifyListeners();
  }

  int? openId;
  Assessment? current;
  String? resultError;
  bool insightLoading = false;
  String? insightError;

  Future<void> openResult(int id) async {
    openId = id;
    if (current?.id != id) current = null;
    resultError = null;
    insightError = null;
    notifyListeners();

    try {
      final result = await api.getAssessment(id);
      if (openId != id) return;
      current = result;
    } catch (e) {
      resultError = errorMessage(e);
    }
    notifyListeners();

    if (current != null && current!.insight == null) await loadInsight();
  }

  Future<void> loadInsight() async {
    final id = current!.id;
    insightLoading = true;
    insightError = null;
    notifyListeners();

    try {
      final result = await api.analyzeAssessment(id);
      if (openId == id) current = result;
      if (latestDetail?.id == id) latestDetail = result;
    } catch (e) {
      insightError = errorMessage(e);
    }
    insightLoading = false;
    notifyListeners();
  }

  void clear() {
    history = [];
    historyLoaded = false;
    historyError = null;
    latestDetail = null;
    current = null;
    notifyListeners();
  }
}
