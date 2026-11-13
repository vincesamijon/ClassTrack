import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/attendance.dart';

class AttendanceService {
  final _client = Supabase.instance.client;

  Future<List<AttendanceRecord>> listForDate({
    required String subjectId,
    required DateTime date,
  }) async {
    final rows = await _client
        .from('attendance')
        .select('student_id, attendance_date, marked_at, status, note, students!inner(name, student_id)')
        .eq('subject_id', subjectId)
        .eq('attendance_date', _dateKey(date))
        .order('name', referencedTable: 'students');
    return rows.map(AttendanceRecord.fromMap).toList();
  }

  Future<List<AttendanceRecord>> listHistory(String subjectId) async {
    final rows = await _client
        .from('attendance')
        .select('student_id, attendance_date, marked_at, status, note, students!inner(name, student_id)')
        .eq('subject_id', subjectId)
        .order('attendance_date', ascending: false)
        .order('name', referencedTable: 'students');
    return rows.map(AttendanceRecord.fromMap).toList();
  }

  Future<List<AttendanceRecord>> listForStudent({
    required String subjectId,
    required String studentId,
  }) async {
    final rows = await _client
        .from('attendance')
        .select('student_id, attendance_date, marked_at, status, note, students!inner(name, student_id)')
        .eq('subject_id', subjectId)
        .eq('student_id', studentId)
        .order('attendance_date', ascending: false);
    return rows.map(AttendanceRecord.fromMap).toList();
  }

  Future<void> saveForDate({
    required String subjectId,
    required DateTime date,
    required Map<String, AttendanceStatus?> statuses,
    String? note,
  }) async {
    final dateKey = _dateKey(date);
    final markedAt = DateTime.now().toUtc().toIso8601String();
    await _client
        .from('attendance')
        .upsert(
          statuses.entries
              .map(
                (entry) => {
                  'subject_id': subjectId,
                  'student_id': entry.key,
                  'attendance_date': dateKey,
                  'marked_at': markedAt,
                    'status': entry.value?.name,
                    'note': note?.trim().isEmpty ?? true ? null : note!.trim(),
                },
              )
              .toList(),
          onConflict: 'subject_id,student_id,attendance_date',
        );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
