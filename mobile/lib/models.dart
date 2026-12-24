const appVersion = '2.0';
const modelVersion = '1.1.0';

class User {
  final int id;
  final String name;
  final String email;
  final String? profilePicUrl;
  final DateTime createdAt;
  final int? age;
  final String? gender;
  final String? country;
  final Map<String, dynamic> goals;
  final String role;

  User.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      email = json['email'],
      profilePicUrl = json['profile_pic_url'],
      createdAt = DateTime.parse(json['created_at']).toLocal(),
      age = json['age'],
      gender = json['gender'],
      country = json['country'],
      goals = json['goals'] ?? {},
      role = json['role'] ?? 'student';

  bool get isAdmin => role == 'admin';

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class PersonalDetails {
  PersonalDetails([User? user]) : age = user?.age ?? 20, gender = user?.gender, country = user?.country ?? 'Pakistan';

  int age;
  String? gender;
  String country;
}

class DailyLog {
  final int id;
  final DateTime date;
  final double score;
  final String band;
  final bool estimated;
  final double socialHours;
  final int unlocks;
  final String stressLevel;
  final double sleepHours;
  final double studyHours;
  final double activityHours;
  final Coach? coach;

  DailyLog.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      date = DateTime.parse(json['date']),
      score = (json['score'] as num).toDouble(),
      band = json['band'],
      estimated = json['estimated'],
      socialHours = (json['avg_daily_usage_hours'] as num).toDouble(),
      unlocks = json['daily_unlocks'],
      stressLevel = json['stress_level'],
      sleepHours = (json['sleep_hours_per_night'] as num).toDouble(),
      studyHours = (json['study_hours'] as num).toDouble(),
      activityHours = (json['physical_activity_hours'] as num).toDouble(),
      coach = json['coach'] == null ? null : Coach.fromJson(json['coach']);
}

class Coach {
  final String mission;
  final String message;
  final bool? previousDone;

  Coach.fromJson(Map<String, dynamic> json)
    : mission = json['mission'],
      message = json['message'],
      previousDone = json['previous_done'];
}

class Habit {
  const Habit(
    this.key,
    this.label,
    this.unit, {
    required this.goal,
    this.min = 0,
    required this.max,
    this.step = 0.5,
    this.atMost = false,
  });
  final String key;
  final String label;
  final String unit;
  final double goal;
  final double min;
  final double max;
  final double step;
  final bool atMost;

  double valueOf(DailyLog log) {
    if (key == 'social_hours') return log.socialHours;
    if (key == 'unlocks') return log.unlocks.toDouble();
    if (key == 'sleep_hours') return log.sleepHours;
    if (key == 'study_hours') return log.studyHours;
    return log.activityHours;
  }

  double goalOf(User? user) => (user?.goals[key] as num?)?.toDouble() ?? goal;

  bool isMet(DailyLog log, User? user) => atMost ? valueOf(log) <= goalOf(user) : valueOf(log) >= goalOf(user);

  String show(double value) => unit.isEmpty ? '${value.round()}' : '${formatNumber(value)} $unit';
}

const habits = [
  Habit('sleep_hours', 'Sleep', 'h', goal: 7.5, min: 4, max: 10),
  Habit('social_hours', 'Social media', 'h', goal: 3, max: 8, atMost: true),
  Habit('unlocks', 'Unlocks', '', goal: 100, min: 20, max: 300, step: 10, atMost: true),
  Habit('study_hours', 'Study', 'h', goal: 3, max: 10),
  Habit('activity_hours', 'Activity', 'h', goal: 1, max: 4),
];

String formatNumber(double value) => value == value.roundToDouble() ? '${value.toInt()}' : value.toStringAsFixed(1);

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
  static const stressLevels = ['Low', 'Medium', 'High', 'Very High'];
  static const countries = [
    'Pakistan',
    'India',
    'Bangladesh',
    'Sri Lanka',
    'Nepal',
    'Maldives',
    'China',
    'Japan',
    'South Korea',
    'Turkey',
    'Russia',
    'UK',
    'Ireland',
    'Germany',
    'France',
    'Spain',
    'Italy',
    'Poland',
    'Denmark',
    'Switzerland',
    'USA',
    'Canada',
    'Mexico',
    'Australia',
    'Other',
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
  DailyQuestion('stress', 'How stressed were you today?', {
    'Low': 1,
    'Medium': 2,
    'High': 3,
    'Very High': 4,
  }, canType: false),
  DailyQuestion('sleep', 'How many hours did you sleep last night?', {'5': 5, '6': 6, '7': 7, '8': 8}, min: 2, max: 12),
  DailyQuestion('study', 'How many hours did you study today?', {'0': 0, '1–2': 1.5, '3–4': 3.5, '5+': 5.5}, max: 14),
  DailyQuestion('activity', 'How long were you physically active today?', {
    'None': 0,
    '30 min': 0.5,
    '1 h': 1,
    '2 h': 2,
  }, max: 6),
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
