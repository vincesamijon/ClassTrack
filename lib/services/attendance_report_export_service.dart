import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/attendance.dart';
import '../models/student.dart';

class AttendanceSummaryEntry {
  const AttendanceSummaryEntry({
    required this.name,
    required this.studentNumber,
    required this.present,
    required this.late,
    required this.absent,
  });

  final String name;
  final String studentNumber;
  final int present;
  final int late;
  final int absent;
}

List<AttendanceSummaryEntry> buildAttendanceSummary(
  List<Student> students,
  List<AttendanceRecord> attendance,
) {
  final counts = <String, List<int>>{
    for (final student in students) student.id: [0, 0, 0],
  };
  for (final record in attendance) {
    final studentCounts = counts[record.studentId];
    if (studentCounts == null) continue;
    switch (record.status) {
      case AttendanceStatus.present:
        studentCounts[0]++;
      case AttendanceStatus.late:
        studentCounts[1]++;
      case AttendanceStatus.absent:
        studentCounts[2]++;
      case null:
        break;
    }
  }

  return students
      .map((student) {
        final studentCounts = counts[student.id]!;
        return AttendanceSummaryEntry(
          name: student.name,
          studentNumber: student.studentId,
          present: studentCounts[0],
          late: studentCounts[1],
          absent: studentCounts[2],
        );
      })
      .toList();
}

enum AttendanceReportFormat { pdf, docx }

class AttendanceReportExportService {
  static Future<Uint8List> createPdf({
    required String subjectName,
    required List<AttendanceSummaryEntry> entries,
    required int accentColor,
  }) async {
    final document = pw.Document();
    final accent = PdfColor.fromInt(accentColor);
    final rows = <List<String>>[
      ['Student', 'Student ID', 'Present', 'Late', 'Absent'],
      ...entries.map(
        (entry) => [
          entry.name,
          entry.studentNumber,
          '${entry.present}',
          '${entry.late}',
          '${entry.absent}',
        ],
      ),
    ];

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'Attendance Summary',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(subjectName, style: const pw.TextStyle(fontSize: 14)),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated ${_dateLabel(DateTime.now())} - ${entries.length} students',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
            columnWidths: const {
              0: pw.FlexColumnWidth(3.2),
              1: pw.FlexColumnWidth(1.7),
              2: pw.FlexColumnWidth(1),
              3: pw.FlexColumnWidth(1),
              4: pw.FlexColumnWidth(1),
            },
            children: [
              for (var index = 0; index < rows.length; index++)
                pw.TableRow(
                  decoration: index == 0
                      ? pw.BoxDecoration(color: accent)
                      : index.isEven
                      ? const pw.BoxDecoration(color: PdfColors.grey100)
                      : null,
                  children: [
                    for (var column = 0; column < rows[index].length; column++)
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(7),
                        child: pw.Text(
                          rows[index][column],
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: index == 0
                                ? pw.FontWeight.bold
                                : pw.FontWeight.normal,
                            color: index == 0 ? PdfColors.white : PdfColors.black,
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );

    return Uint8List.fromList(await document.save());
  }

  static Uint8List createDocx({
    required String subjectName,
    required List<AttendanceSummaryEntry> entries,
    required int accentColor,
  }) {
    final accent = (accentColor & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final rows = [
      ['Student', 'Student ID', 'Present', 'Late', 'Absent'],
      ...entries.map(
        (entry) => [
          entry.name,
          entry.studentNumber,
          '${entry.present}',
          '${entry.late}',
          '${entry.absent}',
        ],
      ),
    ];
    final tableRows = rows.indexed.map((indexedRow) {
      final (index, row) = indexedRow;
      final cells = row.map((value) {
        final shading = index == 0
            ? '<w:shd w:fill="$accent"/>'
            : '';
        final color = index == 0 ? '<w:color w:val="FFFFFF"/>' : '';
        final bold = index == 0 ? '<w:b/>' : '';
        return '<w:tc><w:tcPr>$shading</w:tcPr><w:p><w:r><w:rPr>$bold$color</w:rPr><w:t xml:space="preserve">${_xmlEscape(value)}</w:t></w:r></w:p></w:tc>';
      }).join();
      return '<w:tr>$cells</w:tr>';
    }).join();
    final documentXml = '''
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    <w:p><w:pPr><w:pStyle w:val="Title"/></w:pPr><w:r><w:t>Attendance Summary</w:t></w:r></w:p>
    <w:p><w:r><w:rPr><w:b/></w:rPr><w:t>${_xmlEscape(subjectName)}</w:t></w:r></w:p>
    <w:p><w:r><w:t>Generated ${_xmlEscape(_dateLabel(DateTime.now()))} - ${entries.length} students</w:t></w:r></w:p>
    <w:tbl>
      <w:tblPr>
        <w:tblBorders>
          <w:top w:val="single" w:sz="4" w:color="B8C0CC"/>
          <w:left w:val="single" w:sz="4" w:color="B8C0CC"/>
          <w:bottom w:val="single" w:sz="4" w:color="B8C0CC"/>
          <w:right w:val="single" w:sz="4" w:color="B8C0CC"/>
          <w:insideH w:val="single" w:sz="4" w:color="B8C0CC"/>
          <w:insideV w:val="single" w:sz="4" w:color="B8C0CC"/>
        </w:tblBorders>
      </w:tblPr>
      <w:tblGrid>
        <w:gridCol w:w="4000"/><w:gridCol w:w="2200"/>
        <w:gridCol w:w="1100"/><w:gridCol w:w="1100"/><w:gridCol w:w="1100"/>
      </w:tblGrid>
      $tableRows
    </w:tbl>
    <w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134"/></w:sectPr>
  </w:body>
</w:document>
''';
    final archive = Archive()
      ..add(
        ArchiveFile.string(
          '[Content_Types].xml',
          '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
</Types>''',
        ),
      )
      ..add(
        ArchiveFile.string(
          '_rels/.rels',
          '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>''',
        ),
      )
      ..add(ArchiveFile.string('word/document.xml', documentXml));

    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  static String _dateLabel(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _xmlEscape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');
}
