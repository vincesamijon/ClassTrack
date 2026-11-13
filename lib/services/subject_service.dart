import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/subject.dart';

class SubjectService {
  final _client = Supabase.instance.client;

  Future<List<Subject>> listSubjects() async {
    final rows = await _client.from('subjects').select().order('name');
    final subjects = rows.map(Subject.fromMap).toList();
    subjects.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return subjects;
  }

  Future<Subject> createSubject({
    required String name,
    String? code,
    Map<String, CourseDaySchedule> weeklySchedule = const {},
  }) async {
    final normalizedCode = code?.trim();
    final row = await _client
        .from('subjects')
        .insert({
          'name': name.trim(),
          'code': normalizedCode == null || normalizedCode.isEmpty
              ? null
              : normalizedCode,
          'weekly_schedule': _scheduleMap(weeklySchedule),
        })
        .select()
        .single();
    return Subject.fromMap(row);
  }

  Future<Subject> updateSubject({
    required String id,
    required String name,
    String? code,
    Map<String, CourseDaySchedule> weeklySchedule = const {},
  }) async {
    final normalizedCode = code?.trim();
    final row = await _client
        .from('subjects')
        .update({
          'name': name.trim(),
          'code': normalizedCode == null || normalizedCode.isEmpty
              ? null
              : normalizedCode,
          'weekly_schedule': _scheduleMap(weeklySchedule),
        })
        .eq('id', id)
        .select()
        .single();
    return Subject.fromMap(row);
  }

  Future<void> deleteSubject(String id) async {
    await _client.from('subjects').delete().eq('id', id);
  }

  Map<String, dynamic> _scheduleMap(Map<String, CourseDaySchedule> schedule) =>
      schedule.map((day, times) => MapEntry(day, times.toMap()));
}
