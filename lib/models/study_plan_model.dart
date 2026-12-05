// Generated schedule for a single study day.
class StudyPlanModel {
  const StudyPlanModel({
    required this.date,
    required this.sessions,
  });

  final DateTime date;
  final List<String> sessions;

  factory StudyPlanModel.fromMap(Map<String, dynamic> map) {
    return StudyPlanModel(
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      sessions: (map['sessions'] as List<dynamic>? ?? []).cast<String>(),
    );
  }

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'sessions': sessions,
      };
}
