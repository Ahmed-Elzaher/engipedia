class StudentProgressModel {
  StudentProgressModel({
    required this.streak,
    required this.totalStudyMinutes,
    required this.dailyActivity,
    this.lastStudyDate,
  });

  factory StudentProgressModel.fromJson(Map<String, dynamic> json) {
    final List<DailyActivityModel> daily = [];
    if (json['dailyActivity'] != null) {
      for (var activity in (json['dailyActivity'] as List<dynamic>)) {
        daily
            .add(DailyActivityModel.fromJson(activity as Map<String, dynamic>));
      }
    }

    return StudentProgressModel(
      streak: json['streak'] ?? 0,
      lastStudyDate: json['lastStudyDate'],
      totalStudyMinutes: json['totalStudyMinutes'] ?? 0,
      dailyActivity: daily,
    );
  }
  final int streak;
  final String? lastStudyDate;
  final int totalStudyMinutes;
  final List<DailyActivityModel> dailyActivity;

  Map<String, dynamic> toJson() => {
        'streak': streak,
        'lastStudyDate': lastStudyDate,
        'totalStudyMinutes': totalStudyMinutes,
        'dailyActivity': dailyActivity.map((a) => a.toJson()).toList(),
      };
}

class DailyActivityModel {
  DailyActivityModel({
    required this.date,
    required this.minutes,
  });

  factory DailyActivityModel.fromJson(Map<String, dynamic> json) =>
      DailyActivityModel(
        date: json['date'] ?? '',
        minutes: json['minutes'] ?? 0,
      );
  final String date;
  final int minutes;

  Map<String, dynamic> toJson() => {
        'date': date,
        'minutes': minutes,
      };
}
