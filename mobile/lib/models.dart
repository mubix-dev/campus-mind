// Data classes that turn the backend's JSON into Dart objects.

const appVersion = '1.0';
const modelVersion = '1.1.0'; // same as MODEL_VERSION in backend/src/services/predictor.py

class User {
  final int id;
  final String name;
  final String email;
  final String? profilePicUrl;
  final DateTime createdAt;

  User.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['name'],
        email = json['email'],
        profilePicUrl = json['profile_pic_url'],
        createdAt = DateTime.parse(json['created_at']).toLocal();

  String get firstName => name.split(' ').first;

  /// "Mehak Anwar" → "MA"
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class Insight {
  final String summary;
  final List<String> riskFactors;
  final List<String> recommendations;

  Insight.fromJson(Map<String, dynamic> json)
      : summary = json['summary'] ?? '',
        riskFactors = List<String>.from(json['risk_factors'] ?? []),
        recommendations = List<String>.from(json['recommendations'] ?? []);
}

/// One check-in. The history list only sends id, score, band and date,
/// so the answer fields are null there and filled when one check-in is opened.
class Assessment {
  final int id;
  final double score;
  final String band; // good | moderate | at_risk
  final DateTime createdAt;
  final Insight? insight;

  final double? sleepHours;
  final double? usageHours;
  final double? studyHours;
  final double? activityHours;
  final int? dailyUnlocks;
  final String? stressLevel;

  Assessment.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        score = (json['score'] as num).toDouble(), // JSON may send 7 instead of 7.0
        band = json['band'],
        createdAt = DateTime.parse(json['created_at']).toLocal(),
        insight = json['insight'] == null ? null : Insight.fromJson(json['insight']),
        sleepHours = (json['sleep_hours_per_night'] as num?)?.toDouble(),
        usageHours = (json['avg_daily_usage_hours'] as num?)?.toDouble(),
        studyHours = (json['study_hours'] as num?)?.toDouble(),
        activityHours = (json['physical_activity_hours'] as num?)?.toDouble(),
        dailyUnlocks = json['daily_unlocks'],
        stressLevel = json['stress_level'];
}

String bandLabel(String band) {
  if (band == 'good') return 'Doing well';
  if (band == 'moderate') return 'Moderate';
  return 'At risk';
}

String bandDescription(String band) {
  if (band == 'good') {
    return 'Score of 7.0 or more. Your habits are supporting your wellbeing. Keep it up.';
  }
  if (band == 'moderate') {
    return 'Score between 5.0 and 7.0. Some habits may be wearing you down. Small changes can help.';
  }
  return 'Score below 5.0, or very high stress with very little sleep or heavy phone use. '
      'Please consider talking to someone you trust or your campus counselling service.';
}

/// Allowed check-in answers. Must match the backend EXACTLY (case-sensitive),
/// see backend/src/schemas/assessment.py, otherwise the API returns 422.
class CheckInOptions {
  static const genders = ['Male', 'Female'];
  static const academicLevels = ['High School', 'Undergraduate', 'Graduate'];
  static const platforms = [
    'Facebook', 'Instagram', 'KakaoTalk', 'LINE', 'LinkedIn', 'Snapchat',
    'TikTok', 'Twitter', 'VKontakte', 'WeChat', 'WhatsApp', 'YouTube',
  ];
  static const purposes = ['Education', 'Entertainment', 'Networking', 'News'];
  static const stressLevels = ['Low', 'Medium', 'High', 'Very High'];
  static const countries = [
    'Pakistan', 'India', 'Bangladesh', 'Sri Lanka', 'Nepal', 'Maldives',
    'China', 'Japan', 'South Korea', 'Turkey', 'Russia', 'UK', 'Ireland',
    'Germany', 'France', 'Spain', 'Italy', 'Poland', 'Denmark', 'Switzerland',
    'USA', 'Canada', 'Mexico', 'Australia', 'Other',
  ];
  static final ages = [for (var age = 16; age <= 30; age++) '$age'];
}

/// "today", "yesterday", "3 days ago", "2 weeks ago"…
String timeAgo(DateTime date) {
  final now = DateTime.now();
  final days = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (days <= 0) return 'today';
  if (days == 1) return 'yesterday';
  if (days < 14) return '$days days ago';
  if (days < 60) return '${days ~/ 7} weeks ago';
  return '${days ~/ 30} months ago';
}
