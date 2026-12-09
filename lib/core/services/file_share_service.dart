import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import 'pdf_saver_io.dart' if (dart.library.html) 'pdf_saver_web.dart';

class FileShareService {
  Future<String> download({
    required String filename,
    required Uint8List bytes,
    String mimeType = 'application/pdf',
  }) {
    return saveFile(
      filename: filename,
      bytes: bytes,
      mimeType: mimeType,
      open: mimeType == 'application/pdf',
    );
  }

  Future<void> forward({
    required String filename,
    required Uint8List bytes,
    required String text,
    String mimeType = 'application/pdf',
  }) async {
    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: mimeType, name: filename)],
          text: text,
        ),
      );
      return;
    }
    final path = await saveFile(
      filename: filename,
      bytes: bytes,
      mimeType: mimeType,
    );
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: text),
    );
  }
}
