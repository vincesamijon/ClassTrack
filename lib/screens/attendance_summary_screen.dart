import 'package:flutter/material.dart';

import '../services/attendance_report_export_service.dart';
import '../services/report_file_saver.dart';
import '../services/attendance_service.dart';
import '../services/student_service.dart';

enum _SummarySort {
  nameAscending,
  nameDescending,
  idAscending,
  idDescending,
  present,
  late,
  absent,
}

class AttendanceSummaryScreen extends StatefulWidget {
  const AttendanceSummaryScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  final String subjectId;
  final String subjectName;

  @override
  State<AttendanceSummaryScreen> createState() =>
      _AttendanceSummaryScreenState();
}

class _AttendanceSummaryScreenState extends State<AttendanceSummaryScreen> {
  late Future<List<AttendanceSummaryEntry>> _summary;
  final _searchController = TextEditingController();
  _SummarySort _sort = _SummarySort.nameAscending;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _summary = _loadSummary();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<AttendanceSummaryEntry>> _loadSummary() async {
    final studentsFuture = StudentService().listStudents(widget.subjectId);
    final attendanceFuture = AttendanceService().listHistory(widget.subjectId);
    final students = await studentsFuture;
    final attendance = await attendanceFuture;
    return buildAttendanceSummary(students, attendance);
  }

  List<AttendanceSummaryEntry> _visibleEntries(
    List<AttendanceSummaryEntry> entries,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = entries
        .where(
          (entry) =>
              query.isEmpty ||
              entry.name.toLowerCase().contains(query) ||
              entry.studentNumber.toLowerCase().contains(query),
        )
        .toList();
    filtered.sort((a, b) {
      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      final byId = a.studentNumber.toLowerCase().compareTo(
        b.studentNumber.toLowerCase(),
      );
      return switch (_sort) {
        _SummarySort.nameAscending => byName,
        _SummarySort.nameDescending => -byName,
        _SummarySort.idAscending => byId,
        _SummarySort.idDescending => -byId,
        _SummarySort.present => _countSort(a.present, b.present, byName),
        _SummarySort.late => _countSort(a.late, b.late, byName),
        _SummarySort.absent => _countSort(a.absent, b.absent, byName),
      };
    });
    return filtered;
  }

  int _countSort(int first, int second, int tieBreaker) =>
      second.compareTo(first) == 0 ? tieBreaker : second.compareTo(first);

  Future<void> _export(
    AttendanceReportFormat format,
    List<AttendanceSummaryEntry> entries,
  ) async {
    setState(() => _exporting = true);
    try {
      final accentColor = Theme.of(context).colorScheme.primary.toARGB32();
      final extension = format == AttendanceReportFormat.pdf ? 'pdf' : 'docx';
      final bytes = format == AttendanceReportFormat.pdf
          ? await AttendanceReportExportService.createPdf(
              subjectName: widget.subjectName,
              entries: entries,
              accentColor: accentColor,
            )
          : AttendanceReportExportService.createDocx(
              subjectName: widget.subjectName,
              entries: entries,
              accentColor: accentColor,
            );
      if (!mounted) return;
      final saved = await saveReportFile(
        name: _fileName(),
        extension: extension,
        mimeType: format == AttendanceReportFormat.pdf
            ? 'application/pdf'
            : 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        bytes: bytes,
      );
      if (!mounted) return;
      if (!saved) {
        _showMessage('Save cancelled.');
      } else {
        _showMessage('${extension.toUpperCase()} report saved.');
      }
    } catch (error) {
      if (mounted) _showMessage('Could not save report: $error');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _fileName() {
    final subject = widget.subjectName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final date = DateTime.now();
    return '${subject.isEmpty ? 'class' : subject}_attendance_summary_${date.year}_${date.month.toString().padLeft(2, '0')}_${date.day.toString().padLeft(2, '0')}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance summary'),
        actions: [
          PopupMenuButton<_SummarySort>(
            tooltip: 'Sort students',
            initialValue: _sort,
            enabled: !_exporting,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (context) => [
              _sortOption(_SummarySort.nameAscending, 'Name: A to Z'),
              _sortOption(_SummarySort.nameDescending, 'Name: Z to A'),
              _sortOption(_SummarySort.idAscending, 'Student number: A to Z'),
              _sortOption(_SummarySort.idDescending, 'Student number: Z to A'),
              _sortOption(_SummarySort.present, 'Most present'),
              _sortOption(_SummarySort.late, 'Most late'),
              _sortOption(_SummarySort.absent, 'Most absent'),
            ],
            icon: const Icon(Icons.sort),
          ),
          FutureBuilder<List<AttendanceSummaryEntry>>(
            future: _summary,
            builder: (context, snapshot) =>
                PopupMenuButton<AttendanceReportFormat>(
                  tooltip: 'Save attendance summary',
                  enabled: snapshot.hasData && !_exporting,
                  onSelected: (format) => _export(
                    format,
                    _visibleEntries(snapshot.data ?? const []),
                  ),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: AttendanceReportFormat.pdf,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.picture_as_pdf_outlined),
                        title: Text('Save as PDF'),
                      ),
                    ),
                    PopupMenuItem(
                      value: AttendanceReportFormat.docx,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.description_outlined),
                        title: Text('Save as Word document'),
                      ),
                    ),
                  ],
                  icon: _exporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_alt_outlined),
                ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<AttendanceSummaryEntry>>(
        future: _summary,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 36),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load attendance summary.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: () =>
                          setState(() => _summary = _loadSummary()),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }
          final entries = snapshot.data ?? const <AttendanceSummaryEntry>[];
          final visibleEntries = _visibleEntries(entries);
          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.groups_2_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${entries.length} ${entries.length == 1 ? 'student' : 'students'} • Totals from all recorded attendance',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by student number or name',
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    final refreshed = _loadSummary();
                    setState(() => _summary = refreshed);
                    await refreshed;
                  },
                  child: visibleEntries.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 100),
                            Center(
                              child: Text(
                                entries.isEmpty
                                    ? 'No students have been added to this class.'
                                    : 'No students match your search.',
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: visibleEntries.length,
                          itemBuilder: (context, index) =>
                              _studentCard(context, visibleEntries[index]),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PopupMenuItem<_SummarySort> _sortOption(_SummarySort value, String label) =>
      PopupMenuItem(
        value: value,
        child: Row(
          children: [
            Expanded(child: Text(label)),
            if (_sort == value) const Icon(Icons.check, size: 18),
          ],
        ),
      );

  Widget _studentCard(BuildContext context, AttendanceSummaryEntry entry) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Text(
                    entry.name.trim().isEmpty
                        ? '?'
                        : entry.name.trim()[0].toUpperCase(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.studentNumber,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _countBadge(context, 'Present', entry.present, Colors.green),
                _countBadge(context, 'Late', entry.late, Colors.orange),
                _countBadge(
                  context,
                  'Absent',
                  entry.absent,
                  theme.colorScheme.error,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _countBadge(
    BuildContext context,
    String label,
    int count,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
