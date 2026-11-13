import 'package:flutter/material.dart';

import '../models/subject.dart';
import '../services/subject_service.dart';
import '../widgets/animated_route.dart';
import '../widgets/course_schedule_picker.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  Map<String, CourseDaySchedule> _weeklySchedule = {};
  late final AnimationController _entrance;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
      final subject = await SubjectService().createSubject(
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
    _entrance.dispose();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New course'),
        scrolledUnderElevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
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
                      radius: 27,
                      backgroundColor: theme.colorScheme.onPrimary.withValues(
                        alpha: 0.16,
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: theme.colorScheme.onPrimary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Build your class roster',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Add a course to start organizing students.',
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
            const SizedBox(height: 22),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.18,
              child: Text(
                'Course information',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.28,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a course name.'
                    : null,
                decoration: const InputDecoration(
                  labelText: 'Course name',
                  hintText: 'e.g. Introduction to Computing',
                  prefixIcon: Icon(Icons.menu_book_outlined),
                ),
              ),
            ),
            const SizedBox(height: 16),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.38,
              child: TextFormField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Course code',
                  hintText: 'e.g. CS101',
                  helperText: 'Optional identifier for quick reference',
                  prefixIcon: Icon(Icons.tag_outlined),
                ),
              ),
            ),
            const SizedBox(height: 22),
            StaggeredEntrance(
              animation: _entrance,
              delay: 0.46,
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
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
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
                      : const Text('Save course'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
