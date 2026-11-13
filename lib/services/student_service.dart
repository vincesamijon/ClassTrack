import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student.dart';

class StudentService {
  final _client = Supabase.instance.client;

  Future<List<Student>> listStudents(String subjectId) async {
    final rows = await _client
        .from('students')
        .select()
        .eq('subject_id', subjectId)
        .order('name');
    return rows.map(Student.fromMap).toList();
  }

  Future<Student> createStudent({
    required String subjectId,
    required String name,
    required int age,
    required String address,
    required String yearLevel,
    required String email,
    required String contactNumber,
  }) async {
    final row = await _client.from('students').insert({
      'subject_id': subjectId,
      'name': name.trim(),
      'age': age,
      'address': address.trim(),
      'year_level': yearLevel,
      'email': email.trim().toLowerCase(),
      'contact_number': contactNumber,
    }).select().single();
    return Student.fromMap(row);
  }

  Future<Student> updateStudent({
    required String id,
    required String name,
    required int age,
    required String address,
    required String yearLevel,
    required String email,
    required String contactNumber,
  }) async {
    final row = await _client.from('students').update({
      'name': name.trim(),
      'age': age,
      'address': address.trim(),
      'year_level': yearLevel,
      'email': email.trim().toLowerCase(),
      'contact_number': contactNumber,
    }).eq('id', id).select().single();
    return Student.fromMap(row);
  }
}
