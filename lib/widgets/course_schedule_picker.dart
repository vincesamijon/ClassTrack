import 'package:flutter/material.dart';

import '../models/subject.dart';

class CourseSchedulePicker extends StatelessWidget {
  const CourseSchedulePicker({
    super.key,
    required this.weeklySchedule,
    required this.onScheduleChanged,
    required this.onClear,
  });

  static const _dayCodes = ['M', 'T', 'W', 'Th', 'F', 'Sa', 'Su'];
  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final Map<String, CourseDaySchedule> weeklySchedule;
  final ValueChanged<Map<String, CourseDaySchedule>> onScheduleChanged;
  final VoidCallback onClear;

  static String? encodeTime(TimeOfDay? time) {
    if (time == null) return null;
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }

  static TimeOfDay? decodeTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  static String formatSchedule(
    BuildContext context, {
    required Map<String, CourseDaySchedule> schedule,
  }) {
    return _dayCodes
        .where(schedule.containsKey)
        .map((day) {
          final times = schedule[day]!;
          final start = decodeTime(times.startTime);
          final end = decodeTime(times.endTime);
          if (start == null || end == null) return null;
          final startLabel = start
              .format(context)
              .replaceAll(RegExp(r'\s+'), '');
          final endLabel = end.format(context).replaceAll(RegExp(r'\s+'), '');
          return '$day-$startLabel-$endLabel';
        })
        .whereType<String>()
        .join('\n');
  }

  Future<void> _pickTime(
    BuildContext context, {
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onChanged,
  }) async {
    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (time != null) onChanged(time);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weekly schedule (optional)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: List.generate(_dayCodes.length, (index) {
            final code = _dayCodes[index];
            final selected = weeklySchedule.containsKey(code);
            return FilterChip(
              label: Text(_dayLabels[index]),
              selected: selected,
              onSelected: (value) {
                final schedule = Map<String, CourseDaySchedule>.from(
                  weeklySchedule,
                );
                if (value) {
                  schedule[code] = const CourseDaySchedule();
                } else {
                  schedule.remove(code);
                }
                onScheduleChanged({
                  for (final day in _dayCodes)
                    if (schedule.containsKey(day)) day: schedule[day]!,
                });
              },
            );
          }),
        ),
        ..._dayCodes.where(weeklySchedule.containsKey).map((day) {
          final dayIndex = _dayCodes.indexOf(day);
          final times = weeklySchedule[day]!;
          final startTime = decodeTime(times.startTime);
          final endTime = decodeTime(times.endTime);
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 38,
                  child: Text(
                    _dayLabels[dayIndex],
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(
                      context,
                      initialTime:
                          startTime ?? const TimeOfDay(hour: 8, minute: 0),
                      onChanged: (time) => onScheduleChanged({
                        ...weeklySchedule,
                        day: CourseDaySchedule(
                          startTime: encodeTime(time),
                          endTime: times.endTime,
                        ),
                      }),
                    ),
                    child: Text(startTime?.format(context) ?? 'Start'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(
                      context,
                      initialTime:
                          endTime ?? const TimeOfDay(hour: 9, minute: 0),
                      onChanged: (time) => onScheduleChanged({
                        ...weeklySchedule,
                        day: CourseDaySchedule(
                          startTime: times.startTime,
                          endTime: encodeTime(time),
                        ),
                      }),
                    ),
                    child: Text(endTime?.format(context) ?? 'End'),
                  ),
                ),
              ],
            ),
          );
        }),
        if (weeklySchedule.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.clear, size: 18),
              label: const Text('Clear schedule'),
            ),
          ),
      ],
    );
  }
}
