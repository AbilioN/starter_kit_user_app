import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'document_opener.dart';

/// Opens the PDF in a new tab from a blob, so the portal token never
/// appears in a URL.
class PlatformDocumentOpener implements DocumentOpener {
  @override
  Future<bool> openPdf(List<int> bytes, String fileName) async {
    final blob = web.Blob(
      [Uint8List.fromList(bytes).toJS].toJS,
      web.BlobPropertyBag(type: 'application/pdf'),
    );
    final url = web.URL.createObjectURL(blob);
    return web.window.open(url, '_blank') != null;
  }
}
