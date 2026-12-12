import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'document_opener.dart';

/// Writes the PDF to the app's own cache and hands it to the platform
/// (`open_filex`: an Android intent through its FileProvider, iOS's document
/// interaction, `xdg-open` / `open` / `start` on a desktop).
class PlatformDocumentOpener implements DocumentOpener {
  @override
  Future<bool> openPdf(List<int> bytes, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${safeFileName(fileName)}');
    await file.writeAsBytes(bytes, flush: true);
    final result = await OpenFilex.open(file.path, type: 'application/pdf', uti: 'com.adobe.pdf');
    return result.type == ResultType.done;
  }
}
