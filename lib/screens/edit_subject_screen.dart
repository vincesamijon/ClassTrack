import 'package:flutter/material.dart';

import '../models/subject.dart';
import '../services/subject_service.dart';
import '../widgets/animated_route.dart';
import '../widgets/course_schedule_picker.dart';

class EditSubjectScreen extends StatefulWidget {
  const EditSubjectScreen({super.key, required this.subject});

  final Subject subject;

  @override
  State<EditSubjectScreen> createState() => _EditSubjectScreenState();
}

class _EditSubjectScreenState extends State<EditSubjectScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final AnimationController _entrance;
  late Map<String, CourseDaySchedule> _weeklySchedule;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.subject.name);
    _code = TextEditingController(text: widget.subject.code ?? '');
    _weeklySchedule = Map<String, CourseDaySchedule>.from(
      widget.subject.weeklySchedule,
    );
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Course name is required.');
      return;
    }
    for (final entry in _weeklySchedule.entries) {
      final start = CourseSchedulePicker.decodeTime(entry.value.startTime);
      final end = CourseSchedulePicker.decodeTime(entry.value.endTime);
      if (start == null || end == null) {
        setState(
          () => _error = 'Set a start and end time for every selected day.',
        );
        return;
      }
      if ((end.hour * 60 + end.minute) <= (start.hour * 60 + start.minute)) {
        setState(
          () => _error = 'End time must be later than start time for each day.',
        );
        return;
      }
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final subject = await SubjectService().updateSubject(
        id: widget.subject.id,
        name: _name.text,
        code: _code.text,
        weeklySchedule: _weeklySchedule,
      );
      if (mounted) Navigator.pop(context, subject);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit course')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          StaggeredEntrance(
            animation: _entrance,
            delay: 0,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note_rounded,
                    size: 38,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Keep your course details current for a tidy class workspace.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.2,
            child: Text(
              'Course information',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.3,
            child: TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Course name *',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
            ),
          ),
          const SizedBox(height: 16),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.4,
            child: TextField(
              controller: _code,
              decoration: const InputDecoration(
                labelText: 'Course code (optional)',
                prefixIcon: Icon(Icons.tag_outlined),
              ),
            ),
          ),
          const SizedBox(height: 22),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.48,
            child: CourseSchedulePicker(
              weeklySchedule: _weeklySchedule,
              onScheduleChanged: (schedule) => setState(() {
                _weeklySchedule = schedule;
                _error = null;
              }),
              onClear: () => setState(() {
                _weeklySchedule = {};
                _error = null;
              }),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          ],
          const SizedBox(height: 28),
          StaggeredEntrance(
            animation: _entrance,
            delay: 0.5,
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _loading ? null : _save,
                icon: _loading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.check_rounded),
                label: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save changes'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
