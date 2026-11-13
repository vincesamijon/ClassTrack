import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<bool> saveReportFile({
  required String name,
  required String extension,
  required String mimeType,
  required Uint8List bytes,
}) async {
  final fileName = '$name.$extension';
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: mimeType),
  );
  final objectUrl = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = objectUrl
    ..download = fileName
    ..style.display = 'none';

  try {
    web.document.body?.append(anchor);
    anchor.click();
  } finally {
    anchor.remove();
    web.URL.revokeObjectURL(objectUrl);
  }
  return true;
}
