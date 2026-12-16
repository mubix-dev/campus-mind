import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

/// The check-in history (Home + History tabs) and the one result being viewed.
class AssessmentViewModel extends ChangeNotifier {
  AssessmentViewModel(this.api);
  final ApiService api;

  // ---------------- History ----------------

  List<Assessment> history = []; // newest first
  bool historyLoaded = false; // false = still loading for the first time
  String? historyError;

  /// The newest check-in WITH its AI insight (the history list has no insights).
  /// Home shows its summary and recommendations.
  Assessment? latestDetail;

  Assessment? get latest => history.isEmpty ? null : history.first;

  /// "+0.6 vs last" on Home. Null if there are fewer than 2 check-ins.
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

  // ---------------- One result (score + AI insight) ----------------

  int? openId; // the id of the result on the screen
  Assessment? current; // the result itself, null while loading
  String? resultError;
  bool insightLoading = false;
  String? insightError;

  /// Loads one result, then asks the AI for an insight if it doesn't have one yet.
  Future<void> openResult(int id) async {
    openId = id;
    if (current?.id != id) current = null; // forget the previous result
    resultError = null;
    insightError = null;
    notifyListeners();

    try {
      final result = await api.getAssessment(id);
      if (openId != id) return; // the user already opened another result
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
      if (latestDetail?.id == id) latestDetail = result; // Home shows the new insight too
    } catch (e) {
      insightError = errorMessage(e);
    }
    insightLoading = false;
    notifyListeners();
  }

  /// Forget everything after logout, so the next user doesn't see it.
  void clear() {
    history = [];
    historyLoaded = false;
    historyError = null;
    latestDetail = null;
    current = null;
    notifyListeners();
  }
}
