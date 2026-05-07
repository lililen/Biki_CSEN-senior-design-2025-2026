import 'dart:ui' show Offset;

// On non-web platforms there is no Tesseract; return null so the caller
// falls back to the geometry-only check.
Future<String?> recognizeHandwriting(
    List<List<Offset>> pointGroups, int w, int h) async =>
    null;
