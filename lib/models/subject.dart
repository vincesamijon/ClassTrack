class Subject {
  const Subject({
    required this.id,
    required this.name,
    this.code,
    this.weeklySchedule = const {},
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? code;
  final Map<String, CourseDaySchedule> weeklySchedule;
  final DateTime createdAt;

  factory Subject.fromMap(Map<String, dynamic> map) {
    final rawSchedule = map['weekly_schedule'];
    final schedule = <String, CourseDaySchedule>{};
    if (rawSchedule is Map) {
      for (final entry in rawSchedule.entries) {
        if (entry.key is String && entry.value is Map) {
          schedule[entry.key as String] = CourseDaySchedule.fromMap(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }
    return Subject(
      id: map['id'] as String,
      name: map['name'] as String,
      code: map['code'] as String?,
      weeklySchedule: schedule,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class CourseDaySchedule {
  const CourseDaySchedule({this.startTime, this.endTime});

  final String? startTime;
  final String? endTime;

  factory CourseDaySchedule.fromMap(Map<String, dynamic> map) =>
      CourseDaySchedule(
        startTime: map['start'] as String?,
        endTime: map['end'] as String?,
      );

  Map<String, dynamic> toMap() => {'start': startTime, 'end': endTime};
}
