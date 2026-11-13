import 'package:flutter/material.dart';

import '../models/attendance.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.subjectId,
    required this.students,
  });

  final String subjectId;
  final List<Student> students;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _service = AttendanceService();
  late final DateTime _date;
  late final Map<String, AttendanceStatus?> _statuses;
  final _noteController = TextEditingController();
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _date = DateTime.now();
    _statuses = {for (final student in widget.students) student.id: null};
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    try {
      final records = await _service.listForDate(
        subjectId: widget.subjectId,
        date: _date,
      );
      for (final record in records) {
        _statuses[record.studentId] = record.status;
        if (record.note?.isNotEmpty ?? false) {
          _noteController.text = record.note!;
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _FinalizeAttendanceDialog(
        date: _date,
        presentCount: _statuses.values
            .where((status) => status == AttendanceStatus.present)
            .length,
        absentCount: _statuses.values
            .where((status) => status == AttendanceStatus.absent)
            .length,
        lateCount: _statuses.values
            .where((status) => status == AttendanceStatus.late)
            .length,
        unmarkedCount: _statuses.values
            .where((status) => status == null)
            .length,
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _submitting = true);
    try {
      await _service.saveForDate(
        subjectId: widget.subjectId,
        date: _date,
        statuses: _statuses,
        note: _noteController.text,
      );
      if (mounted) {
        final colors = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            backgroundColor: colors.primary,
            duration: const Duration(milliseconds: 2800),
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: colors.onPrimary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Attendance submitted successfully.',
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit attendance: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _markRemaining(AttendanceStatus status) {
    final remaining = _statuses.values.where((value) => value == null).length;
    if (remaining == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All students already have a status.')),
      );
      return;
    }
    setState(() {
      _statuses.updateAll((studentId, current) => current ?? status);
    });
    final label = switch (status) {
      AttendanceStatus.present => 'Present',
      AttendanceStatus.absent => 'Absent',
      AttendanceStatus.late => 'Late',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(milliseconds: 2200),
        content: Row(
          children: [
            Icon(
              status == AttendanceStatus.present
                  ? Icons.check_circle_outline
                  : status == AttendanceStatus.late
                  ? Icons.schedule_outlined
                  : Icons.person_off_outlined,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$remaining remaining student${remaining == 1 ? '' : 's'} marked $label.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(_date);
    return Scaffold(
      appBar: AppBar(title: const Text('Mark attendance')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(_submitting ? 'Submitting...' : 'Submit attendance'),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule),
                      const SizedBox(width: 8),
                      Text(
                        '$dateLabel • ${TimeOfDay.now().format(context)}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Choose a status, or leave blank if not yet arrived.',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Note for this day (optional)',
                      hintText: 'Midterm, school event, or other context',
                      prefixIcon: Icon(Icons.edit_note_outlined),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Mark all unmarked',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _BulkStatusButton(
                          label: 'Present',
                          icon: Icons.person_outline,
                          onPressed: () =>
                              _markRemaining(AttendanceStatus.present),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BulkStatusButton(
                          label: 'Late',
                          icon: Icons.schedule_outlined,
                          onPressed: () =>
                              _markRemaining(AttendanceStatus.late),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BulkStatusButton(
                          label: 'Absent',
                          icon: Icons.person_off_outlined,
                          onPressed: () =>
                              _markRemaining(AttendanceStatus.absent),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: _AttendanceLegend(),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.students.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final student = widget.students[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      student.studentId,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              _AttendanceStatusSelector(
                                value: _statuses[student.id],
                                onChanged: (status) => setState(
                                  () => _statuses[student.id] = status,
                                ),
                              ),
                            ],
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

class _AttendanceLegend extends StatelessWidget {
  const _AttendanceLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _LegendItem(letter: 'P', label: 'Present', color: Colors.green),
        _LegendItem(letter: 'L', label: 'Late', color: Colors.yellow),
        _LegendItem(letter: 'A', label: 'Absent', color: Colors.red),
      ],
    );
  }
}

class _BulkStatusButton extends StatelessWidget {
  const _BulkStatusButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      icon: Icon(icon, size: 17),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, maxLines: 1, softWrap: false),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.letter,
    required this.label,
    required this.color,
  });

  final String letter;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusCircle(letter: letter, color: color),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _AttendanceStatusSelector extends StatelessWidget {
  const _AttendanceStatusSelector({
    required this.value,
    required this.onChanged,
  });

  final AttendanceStatus? value;
  final ValueChanged<AttendanceStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusButton(
          letter: 'P',
          label: 'Present',
          color: Colors.green,
          selected: value == AttendanceStatus.present,
          onTap: () => onChanged(
            value == AttendanceStatus.present ? null : AttendanceStatus.present,
          ),
        ),
        const SizedBox(width: 5),
        _StatusButton(
          letter: 'L',
          label: 'Late',
          color: Colors.yellow,
          selected: value == AttendanceStatus.late,
          onTap: () => onChanged(
            value == AttendanceStatus.late ? null : AttendanceStatus.late,
          ),
        ),
        const SizedBox(width: 5),
        _StatusButton(
          letter: 'A',
          label: 'Absent',
          color: Colors.red,
          selected: value == AttendanceStatus.absent,
          onTap: () => onChanged(
            value == AttendanceStatus.absent ? null : AttendanceStatus.absent,
          ),
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.letter,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: _StatusCircle(
            letter: letter,
            color: color,
            selected: selected,
          ),
        ),
      ),
    );
  }
}

class _StatusCircle extends StatelessWidget {
  const _StatusCircle({
    required this.letter,
    required this.color,
    this.selected = false,
  });

  final String letter;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? color.withValues(alpha: 0.38) : Colors.transparent,
          border: Border.all(color: color, width: selected ? 2.2 : 1.4),
        ),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _FinalizeAttendanceDialog extends StatefulWidget {
  const _FinalizeAttendanceDialog({
    required this.date,
    required this.presentCount,
    required this.absentCount,
    required this.lateCount,
    required this.unmarkedCount,
  });

  final DateTime date;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int unmarkedCount;

  @override
  State<_FinalizeAttendanceDialog> createState() =>
      _FinalizeAttendanceDialogState();
}

class _FinalizeAttendanceDialogState extends State<_FinalizeAttendanceDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateLabel = MaterialLocalizations.of(
      context,
    ).formatMediumDate(widget.date);
    return AlertDialog(
      icon: ScaleTransition(
        scale: CurvedAnimation(parent: _animation, curve: Curves.elasticOut),
        child: CircleAvatar(
          radius: 30,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.fact_check_rounded,
            color: theme.colorScheme.primary,
            size: 30,
          ),
        ),
      ),
      title: const Text('Finalize attendance?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Save the class record for $dateLabel?',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _AttendanceSummary(
                  icon: Icons.check_circle_outline,
                  label: 'Present',
                  count: widget.presentCount,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AttendanceSummary(
                  icon: Icons.cancel_outlined,
                  label: 'Absent',
                  count: widget.absentCount,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AttendanceSummary(
                  icon: Icons.schedule_outlined,
                  label: 'Late',
                  count: widget.lateCount,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${widget.unmarkedCount} student${widget.unmarkedCount == 1 ? '' : 's'} left not marked.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          Text(
            'Existing marks for this date will be replaced.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Review again'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Confirm & save'),
        ),
      ],
    );
  }
}

class _AttendanceSummary extends StatelessWidget {
  const _AttendanceSummary({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 3),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
