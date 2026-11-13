import 'package:flutter/material.dart';

import '../models/attendance.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../widgets/animated_route.dart';
import '../widgets/year_level_style.dart';
import 'edit_student_screen.dart';

class StudentDetailsScreen extends StatefulWidget {
  const StudentDetailsScreen({
    super.key,
    required this.student,
    this.subjectId,
  });

  final Student student;
  final String? subjectId;

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late Future<List<AttendanceRecord>> _attendance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _attendance = widget.subjectId == null
        ? Future.value(const <AttendanceRecord>[])
        : AttendanceService().listForStudent(
            subjectId: widget.subjectId!,
            studentId: widget.student.id,
          );
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final student = widget.student;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student profile'),
        scrolledUnderElevation: 0,
        actions: [
          if (widget.subjectId != null)
            IconButton(
              tooltip: 'Edit student',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final updated = await Navigator.push<Student>(
                  context,
                  AnimatedPageRoute(
                    builder: (_) => EditStudentScreen(
                      subjectId: widget.subjectId!,
                      student: student,
                    ),
                  ),
                );
                if (!context.mounted) return;
                if (updated != null) Navigator.pop(context, updated);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          StaggeredEntrance(
            animation: _entrance,
            delay: 0,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: theme.colorScheme.onPrimary.withValues(
                      alpha: 0.16,
                    ),
                    foregroundColor: theme.colorScheme.onPrimary,
                    child: Text(
                      student.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          student.studentId,
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary.withValues(
                              alpha: 0.82,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.18,
            child: Text(
              'Personal information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.28,
            child: _InfoCard(
              icon: Icons.badge_outlined,
              label: 'Student ID',
              value: student.studentId,
            ),
          ),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.34,
            child: _InfoCard(
              icon: Icons.cake_outlined,
              label: 'Age',
              value: '${student.age} years old',
            ),
          ),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.4,
            child: _InfoCard(
              icon: Icons.school_outlined,
              label: 'Year level',
              value: student.yearLevel,
              accent: yearLevelColor(student.yearLevel),
            ),
          ),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.46,
            child: _InfoCard(
              icon: Icons.location_on_outlined,
              label: 'Address',
              value: student.address,
            ),
          ),
          const SizedBox(height: 14),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.54,
            child: Text(
              'Contact information',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.64,
            child: _InfoCard(
              icon: Icons.email_outlined,
              label: 'Email address',
              value: student.email,
            ),
          ),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.72,
            child: _InfoCard(
              icon: Icons.phone_outlined,
              label: 'Contact number',
              value: student.contactNumber,
            ),
          ),
          if (widget.subjectId != null) ...[
            const SizedBox(height: 14),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.8,
              child: Text(
                'Attendance remarks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.86,
              child: _AttendanceRemarks(attendance: _attendance),
            ),
          ],
        ],
      ),
    );
  }
}

class _AttendanceRemarks extends StatelessWidget {
  const _AttendanceRemarks({required this.attendance});

  final Future<List<AttendanceRecord>> attendance;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AttendanceRecord>>(
      future: attendance,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(22),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (snapshot.hasError) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Attendance could not be loaded.'),
            ),
          );
        }
        final records = snapshot.data ?? [];
        if (records.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(
                    Icons.event_available_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('No attendance records yet.')),
                ],
              ),
            ),
          );
        }
        final present = records
            .where((record) => record.status == AttendanceStatus.present)
            .length;
        final late = records
          .where((record) => record.status == AttendanceStatus.late)
          .length;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _AttendanceMetric(
                    label: 'Present',
                    value: present,
                    color: Colors.green,
                    icon: Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AttendanceMetric(
                    label: 'Late',
                    value: late,
                    color: Colors.orange,
                    icon: Icons.schedule_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var index = 0; index < records.length; index++)
                    _AttendanceRemarkTile(record: records[index], index: index),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AttendanceMetric extends StatelessWidget {
  const _AttendanceMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceRemarkTile extends StatelessWidget {
  const _AttendanceRemarkTile({required this.record, required this.index});

  final AttendanceRecord record;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isPresent = record.status == AttendanceStatus.present;
    final isLate = record.status == AttendanceStatus.late;
    final isAbsent = record.status == AttendanceStatus.absent;
    final color = isPresent
        ? Colors.green
      : isLate
        ? Colors.orange
      : isAbsent
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.outline;
    final label = isPresent
      ? 'Present'
      : isLate
        ? 'Late'
        : isAbsent
          ? 'Absent'
          : 'Not marked';
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(record.attendanceDate);
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 320 + index * 70),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(12 * (1 - value), 0),
          child: child,
        ),
      ),
      child: ListTile(
        leading: Icon(
            isPresent
              ? Icons.check_circle
              : isLate
                ? Icons.schedule_outlined
                : isAbsent
                    ? Icons.cancel
                    : Icons.remove_circle_outline,
          color: color,
        ),
        title: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        subtitle: Text('$date • ${TimeOfDay.fromDateTime(record.markedAt).format(context)}'),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          icon,
          color: accent ?? Theme.of(context).colorScheme.primary,
        ),
        title: Text(label, style: Theme.of(context).textTheme.labelMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(value, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
    );
  }
}
