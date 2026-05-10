import 'dart:ui' show Offset;

// On non-web platforms there is no Tesseract; return null so callers
// fall back to geometry-only checks.
Future<String?> recognizeHandwriting(
    List<List<Offset>> pointGroups, int w, int h) async => null;

Future<String?> recognizeHandwritingAnswer(
    List<List<Offset>> pointGroups, int w, int h) async => null;
