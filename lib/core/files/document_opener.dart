import 'document_opener_io.dart' if (dart.library.js_interop) 'document_opener_web.dart' as platform;

/// Opens a document the app downloaded (a proposal's PDF) the way the
/// platform opens files: the system's PDF viewer on a phone (or its "open
/// with" choice), the default application on a desktop, a new tab on the
/// web. The bytes were fetched with the portal token; nothing else ever
/// sees it.
abstract class DocumentOpener {
  /// True when something opened it.
  Future<bool> openPdf(List<int> bytes, String fileName);

  factory DocumentOpener() = platform.PlatformDocumentOpener;
}

/// A file name the platform accepts: letters, digits, dots and dashes.
String safeFileName(String name) {
  final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '-').replaceAll(RegExp(r'-{2,}'), '-');
  return cleaned.isEmpty ? 'document.pdf' : cleaned;
}
