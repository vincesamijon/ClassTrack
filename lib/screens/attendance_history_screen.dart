import 'package:flutter/material.dart';

import '../models/attendance.dart';
import '../services/attendance_service.dart';

typedef _AttendanceByDate = Map<DateTime, List<AttendanceRecord>>;
typedef _AttendanceByMonth = Map<DateTime, _AttendanceByDate>;
typedef _AttendanceByYear = Map<int, _AttendanceByMonth>;

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key, required this.subjectId});
  final String subjectId;

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late Future<List<AttendanceRecord>> _history;
  bool _ascending = false;

  @override
  void initState() {
    super.initState();
    _history = AttendanceService().listHistory(widget.subjectId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance history'),
        actions: [
          PopupMenuButton<bool>(
            tooltip: 'Sort attendance history',
            initialValue: _ascending,
            onSelected: (ascending) => setState(() => _ascending = ascending),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: true,
                child: Row(
                  children: [
                    const Icon(Icons.arrow_upward),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Earliest to latest')),
                    if (_ascending) const Icon(Icons.check),
                  ],
                ),
              ),
              PopupMenuItem(
                value: false,
                child: Row(
                  children: [
                    const Icon(Icons.arrow_downward),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Latest to earliest')),
                    if (!_ascending) const Icon(Icons.check),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<AttendanceRecord>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final records = snapshot.data ?? [];
          if (records.isEmpty) {
            return const Center(
              child: Text('No attendance has been submitted yet.'),
            );
          }
          final sortedRecords = [...records]
            ..sort(
              (a, b) => _ascending
                  ? a.attendanceDate.compareTo(b.attendanceDate)
                  : b.attendanceDate.compareTo(a.attendanceDate),
            );
          final firstAttendance = records
              .map((record) => record.attendanceDate)
              .reduce((a, b) => a.isBefore(b) ? a : b);
          final academicYearStartMonth = firstAttendance.month;
          final _AttendanceByYear grouped = {};
          for (final record in sortedRecords) {
            final date = record.attendanceDate;
            final yearStart = date.month < academicYearStartMonth
                ? date.year - 1
                : date.year;
            final month = DateTime(date.year, date.month);
            final day = DateTime(date.year, date.month, date.day);
            grouped
                .putIfAbsent(yearStart, () => {})
                .putIfAbsent(month, () => {})
                .putIfAbsent(day, () => [])
                .add(record);
          }
          return RefreshIndicator(
            onRefresh: () async => setState(
              () =>
                  _history = AttendanceService().listHistory(widget.subjectId),
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: _orderedEntries(grouped).map((yearEntry) {
                final months = yearEntry.value;
                final attendanceDays = months.values.fold<int>(
                  0,
                  (count, days) => count + days.length,
                );
                return Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    leading: const Icon(Icons.school_outlined),
                    title: Text(
                      'Academic Year ${yearEntry.key}-${yearEntry.key + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${months.length} months • $attendanceDays attendance dates',
                    ),
                    children: _orderedEntries(months).map((monthEntry) {
                      final days = monthEntry.value;
                      return ExpansionTile(
                        leading: const Icon(Icons.calendar_month_outlined),
                        title: Text(
                          MaterialLocalizations.of(
                            context,
                          ).formatMonthYear(monthEntry.key),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${days.length} attendance ${days.length == 1 ? 'date' : 'dates'}',
                        ),
                        children: _orderedEntries(days).map((dayEntry) {
                          return _buildDateCard(context, dayEntry);
                        }).toList(),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  List<MapEntry<K, V>> _orderedEntries<K extends Comparable<K>, V>(
    Map<K, V> entries,
  ) {
    final ordered = entries.entries.toList()
      ..sort(
        (a, b) => _ascending ? a.key.compareTo(b.key) : b.key.compareTo(a.key),
      );
    return ordered;
  }

  Widget _buildDateCard(
    BuildContext context,
    MapEntry<DateTime, List<AttendanceRecord>> entry,
  ) {
    final present = entry.value
        .where((record) => record.status == AttendanceStatus.present)
        .length;
    final late = entry.value
        .where((record) => record.status == AttendanceStatus.late)
        .length;
    final absent = entry.value
        .where((record) => record.status == AttendanceStatus.absent)
        .length;
    final studentTiles = entry.value.map((record) {
      final isPresent = record.status == AttendanceStatus.present;
      final isLate = record.status == AttendanceStatus.late;
      final isAbsent = record.status == AttendanceStatus.absent;
      final statusLabel = isPresent
          ? 'Present'
          : isLate
          ? 'Late'
          : isAbsent
          ? 'Absent'
          : 'Not marked';
      return ListTile(
        leading: Icon(
          isPresent
              ? Icons.check_circle
              : isLate
              ? Icons.schedule_outlined
              : isAbsent
              ? Icons.cancel
              : Icons.remove_circle_outline,
          color: isPresent
              ? Colors.green
              : isLate
              ? Colors.orange
              : isAbsent
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.outline,
        ),
        title: Text(record.studentName),
        subtitle: Text(
          '${record.studentNumber} • Marked ${TimeOfDay.fromDateTime(record.markedAt).format(context)}',
        ),
        trailing: Text(statusLabel),
      );
    }).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ExpansionTile(
        leading: const Icon(Icons.calendar_today_outlined),
        title: Text(
          MaterialLocalizations.of(context).formatMediumDate(entry.key),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$present present • $late late • $absent absent • ${entry.value.length - present - late - absent} not marked',
            ),
            if (entry.value.first.note?.isNotEmpty ?? false)
              Text('Note: ${entry.value.first.note}'),
          ],
        ),
        children: studentTiles,
      ),
    );
  }
}
