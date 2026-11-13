import 'package:flutter/material.dart';

import '../models/student.dart';

class StudentListTile extends StatelessWidget {
  const StudentListTile({
    super.key,
    required this.student,
    required this.onTap,
  });
  final Student student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: onTap,
        leading: CircleAvatar(
          child: Text(student.name.substring(0, 1).toUpperCase()),
        ),
        title: Text(
          student.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text('${student.studentId} • ${student.yearLevel}'),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
