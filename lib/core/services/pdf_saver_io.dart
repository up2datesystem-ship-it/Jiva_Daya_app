import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<String> saveFile({
  required String filename,
  required List<int> bytes,
  required String mimeType,
  bool open = false,
}) async {
  final downloads = await getDownloadsDirectory();
  final directory = downloads ?? await getApplicationDocumentsDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$filename');
  await file.writeAsBytes(bytes, flush: true);
  if (open) {
    try {
      await OpenFilex.open(file.path);
    } catch (_) {
      // The file is already saved. Opening is a convenience.
    }
  }
  return file.path;
}
