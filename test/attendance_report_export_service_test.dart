import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studentrecord/models/attendance.dart';
import 'package:studentrecord/models/student.dart';
import 'package:studentrecord/services/attendance_report_export_service.dart';

void main() {
  final students = [
    Student(
      id: 'student-1',
      studentId: 'S-001',
      name: 'Alex Example',
      age: 20,
      address: '',
      yearLevel: 'First year',
      email: '',
      contactNumber: '',
    ),
    Student(
      id: 'student-2',
      studentId: 'S-002',
      name: 'Sam No Record',
      age: 20,
      address: '',
      yearLevel: 'First year',
      email: '',
      contactNumber: '',
    ),
  ];

  test(
    'builds totals for the whole roster, including zero-attendance students',
    () {
      final records = [
        _record('student-1', AttendanceStatus.present),
        _record('student-1', AttendanceStatus.present),
        _record('student-1', AttendanceStatus.late),
        _record('student-1', AttendanceStatus.absent),
        _record('student-1', null),
      ];

      final summary = buildAttendanceSummary(students, records);

      expect(summary, hasLength(2));
      expect(summary.first.present, 2);
      expect(summary.first.late, 1);
      expect(summary.first.absent, 1);
      expect(summary.last.present, 0);
      expect(summary.last.late, 0);
      expect(summary.last.absent, 0);
    },
  );

  test('creates a PDF report', () async {
    final bytes = await AttendanceReportExportService.createPdf(
      subjectName: 'Science',
      entries: const [
        AttendanceSummaryEntry(
          name: 'Alex Example',
          studentNumber: 'S-001',
          present: 2,
          late: 1,
          absent: 0,
        ),
      ],
      accentColor: 0xFF336699,
    );

    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('creates a Word document with escaped report content', () {
    final bytes = AttendanceReportExportService.createDocx(
      subjectName: 'Science & Math',
      entries: const [
        AttendanceSummaryEntry(
          name: 'Alex <Example>',
          studentNumber: 'S-001',
          present: 2,
          late: 1,
          absent: 0,
        ),
      ],
      accentColor: 0xFF336699,
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    final document = utf8.decode(
      archive.findFile('word/document.xml')!.content,
    );

    expect(document, contains('Science &amp; Math'));
    expect(document, contains('Alex &lt;Example&gt;'));
    expect(document, contains('S-001'));
  });
}

AttendanceRecord _record(String studentId, AttendanceStatus? status) =>
    AttendanceRecord(
      studentId: studentId,
      studentName: 'Student',
      studentNumber: studentId,
      attendanceDate: DateTime(2026, 10, 1),
      markedAt: DateTime(2026, 10, 1, 8),
      note: null,
      status: status,
    );
