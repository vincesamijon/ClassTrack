import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

Future<bool> saveReportFile({
  required String name,
  required String extension,
  required String mimeType,
  required Uint8List bytes,
}) async {
  final fileName = '$name.$extension';
  final location = await getSaveLocation(
    suggestedName: fileName,
    acceptedTypeGroups: [
      XTypeGroup(label: extension.toUpperCase(), extensions: [extension]),
    ],
  );
  if (location == null) return false;

  await XFile.fromData(bytes, mimeType: mimeType, name: fileName).saveTo(
    location.path,
  );
  return true;
}
