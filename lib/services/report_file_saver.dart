import 'dart:typed_data';

import 'report_file_saver_stub.dart'
    if (dart.library.js_interop) 'report_file_saver_web.dart' as platform;

Future<bool> saveReportFile({
  required String name,
  required String extension,
  required String mimeType,
  required Uint8List bytes,
}) => platform.saveReportFile(
  name: name,
  extension: extension,
  mimeType: mimeType,
  bytes: bytes,
);
