const appVersion = '1.0';
const modelVersion = '1.1.0';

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

class Assessment {
  final int id;
  final double score;
  final String band;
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
        score = (json['score'] as num).toDouble(),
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

class DailyQuestion {
  const DailyQuestion(this.id, this.text, this.choices, {this.canType = true, this.min = 0, this.max = 24});
  final String id;
  final String text;
  final Map<String, double> choices;
  final bool canType;
  final double min;
  final double max;

  double? valueOf(String answer) {
    final value = choices[answer] ?? double.tryParse(answer);
    if (value == null || value < min || value > max) return null;
    return value;
  }
}

const dailyQuestions = [
  DailyQuestion('stress', 'How stressed were you today?', {'Low': 1, 'Medium': 2, 'High': 3, 'Very High': 4},
      canType: false),
  DailyQuestion('sleep', 'How many hours did you sleep last night?', {'5': 5, '6': 6, '7': 7, '8': 8}, min: 2, max: 12),
  DailyQuestion('study', 'How many hours did you study today?', {'0': 0, '1–2': 1.5, '3–4': 3.5, '5+': 5.5}, max: 14),
  DailyQuestion('activity', 'How long were you physically active today?',
      {'None': 0, '30 min': 0.5, '1 h': 1, '2 h': 2}, max: 6),
];

String timeAgo(DateTime date) {
  final now = DateTime.now();
  final days = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (days <= 0) return 'today';
  if (days == 1) return 'yesterday';
  if (days < 14) return '$days days ago';
  if (days < 60) return '${days ~/ 7} weeks ago';
  return '${days ~/ 30} months ago';
}
