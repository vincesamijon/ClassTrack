import 'package:flutter/material.dart';

import '../models/student.dart';
import '../models/subject.dart';
import '../services/student_service.dart';
import '../widgets/sort_dropdown.dart';
import '../widgets/student_list_tile.dart';
import '../widgets/animated_route.dart';
import 'add_student_screen.dart';
import 'attendance_summary_screen.dart';
import 'attendance_history_screen.dart';
import 'attendance_screen.dart';
import 'student_details_screen.dart';

class SubjectDetailScreen extends StatefulWidget {
  const SubjectDetailScreen({super.key, required this.subject});
  final Subject subject;

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  late Future<List<Student>> _students;
  final _search = TextEditingController();
  StudentSort _sort = StudentSort.surname;

  @override
  void initState() {
    super.initState();
    _students = StudentService().listStudents(widget.subject.id);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addStudent() async {
    final student = await Navigator.push<Student>(
      context,
      AnimatedPageRoute(
        builder: (_) => AddStudentScreen(subjectId: widget.subject.id),
      ),
    );
    if (student != null && mounted) {
      setState(
        () => _students = StudentService().listStudents(widget.subject.id),
      );
    }
  }

  Future<void> _openAttendance() async {
    final students = await _students;
    if (!mounted) {
      return;
    }
    final alphabeticalStudents = [...students]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    await Navigator.push(
      context,
      AnimatedPageRoute(
        builder: (_) => AttendanceScreen(
          subjectId: widget.subject.id,
          students: alphabeticalStudents,
        ),
      ),
    );
  }

  List<Student> _visible(List<Student> students) {
    final query = _search.text.trim().toLowerCase();
    final filtered = students
        .where(
          (student) =>
              query.isEmpty ||
              student.studentId.toLowerCase().contains(query) ||
              student.name.toLowerCase().contains(query),
        )
        .toList();
    filtered.sort((a, b) {
      if (_sort == StudentSort.id) return a.studentId.compareTo(b.studentId);
      if (_sort == StudentSort.idDescending) {
        return b.studentId.compareTo(a.studentId);
      }
      if (_sort == StudentSort.yearLevel) {
        return a.yearLevel.compareTo(b.yearLevel);
      }
      if (_sort == StudentSort.yearLevelDescending) {
        return b.yearLevel.compareTo(a.yearLevel);
      }
      final aSurname = a.name.trim().split(' ').last.toLowerCase();
      final bSurname = b.name.trim().split(' ').last.toLowerCase();
      if (_sort == StudentSort.surnameDescending) {
        return bSurname.compareTo(aSurname);
      }
      return aSurname.compareTo(bSurname);
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject.name)),
      body: Column(
        children: [
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: 0, end: 1),
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            ),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    child: Text(
                      widget.subject.name.substring(0, 1).toUpperCase(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Students',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subject.code?.isNotEmpty == true
                              ? widget.subject.code!
                              : 'Class list',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _addStudent,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Add student'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _openAttendance,
                  tooltip: 'Mark attendance',
                  icon: const Icon(Icons.fact_check_outlined),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => Navigator.push(
                    context,
                    AnimatedPageRoute(
                      builder: (_) =>
                          AttendanceHistoryScreen(subjectId: widget.subject.id),
                    ),
                  ),
                  tooltip: 'View attendance',
                  icon: const Icon(Icons.history),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => Navigator.push(
                    context,
                    AnimatedPageRoute(
                      builder: (_) => AttendanceSummaryScreen(
                        subjectId: widget.subject.id,
                        subjectName: widget.subject.name,
                      ),
                    ),
                  ),
                  tooltip: 'Attendance summary',
                  icon: const Icon(Icons.analytics_outlined),
                ),
                const SizedBox(width: 8),
                SortDropdown(
                  value: _sort,
                  onChanged: (value) => setState(() => _sort = value),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                isDense: true,
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by ID or name',
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Student>>(
              future: _students,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }
                final students = _visible(snapshot.data ?? []);
                if (students.isEmpty) {
                  return const Center(child: Text('No matching students.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: students.length,
                  itemBuilder: (context, index) =>
                      TweenAnimationBuilder<double>(
                        duration: Duration(milliseconds: 280 + index * 45),
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: 0, end: 1),
                        builder: (context, value, child) => Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - value)),
                            child: child,
                          ),
                        ),
                        child: StudentListTile(
                          student: students[index],
                          onTap: () =>
                              Navigator.push(
                                context,
                                AnimatedPageRoute(
                                  builder: (_) => StudentDetailsScreen(
                                    student: students[index],
                                    subjectId: widget.subject.id,
                                  ),
                                ),
                              ).then((updated) {
                                if (updated is Student && mounted) {
                                  setState(
                                    () => _students = StudentService()
                                        .listStudents(widget.subject.id),
                                  );
                                }
                              }),
                        ),
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
