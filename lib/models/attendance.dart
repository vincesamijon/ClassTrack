enum AttendanceStatus { present, absent, late }

class AttendanceRecord {
  const AttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.studentNumber,
    required this.attendanceDate,
    required this.markedAt,
    required this.note,
    required this.status,
  });

  final String studentId;
  final String studentName;
  final String studentNumber;
  final DateTime attendanceDate;
  final DateTime markedAt;
  final String? note;
  final AttendanceStatus? status;

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    final student = map['students'] as Map<String, dynamic>? ?? {};
    return AttendanceRecord(
      studentId: map['student_id'] as String,
      studentName: student['name'] as String? ?? 'Unknown student',
      studentNumber: student['student_id'] as String? ?? '',
      attendanceDate: DateTime.parse(map['attendance_date'] as String),
      markedAt: DateTime.parse(map['marked_at'] as String).toLocal(),
      note: map['note'] as String?,
      status: switch (map['status'] as String?) {
        'present' => AttendanceStatus.present,
        'absent' => AttendanceStatus.absent,
        'late' => AttendanceStatus.late,
        _ => null,
      },
    );
  }
}
