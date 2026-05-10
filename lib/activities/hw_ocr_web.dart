import 'dart:math' show pi;
import 'dart:ui' show Offset;
import 'dart:js_interop';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

// Calls the JS wrappers defined in web/index.html.
@JS('callTesseract')
external JSPromise<JSString> _callTesseract(JSString dataUrl);

@JS('callTesseractAnswer')
external JSPromise<JSString> _callTesseractAnswer(JSString dataUrl);

/// Renders [pointGroups] as black strokes on a white HTML canvas (2× scale)
/// and returns the data-URL PNG ready for Tesseract.
String _drawToDataUrl(List<List<Offset>> pointGroups, int w, int h) {
  const scale = 2;
  final canvas = html.CanvasElement(width: w * scale, height: h * scale);
  final ctx = canvas.context2D;

  ctx.fillStyle = 'white';
  ctx.fillRect(0, 0, w * scale, h * scale);

  ctx.strokeStyle = 'black';
  ctx.lineWidth = 18.0 * scale;
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  ctx.fillStyle = 'black';

  for (final pts in pointGroups) {
    if (pts.isEmpty) continue;
    if (pts.length == 1) {
      ctx.beginPath();
      ctx.arc(pts.first.dx * scale, pts.first.dy * scale, 9.0 * scale, 0, 2 * pi);
      ctx.fill();
    } else {
      ctx.beginPath();
      ctx.moveTo(pts.first.dx * scale, pts.first.dy * scale);
      for (final pt in pts.skip(1)) {
        ctx.lineTo(pt.dx * scale, pt.dy * scale);
      }
      ctx.stroke();
    }
  }

  return canvas.toDataUrl('image/png');
}

/// General OCR — used for expression validation.
Future<String?> recognizeHandwriting(
    List<List<Offset>> pointGroups, int w, int h) async {
  final dataUrl = _drawToDataUrl(pointGroups, w, h);
  try {
    final jsResult = await _callTesseract(dataUrl.toJS).toDart;
    return jsResult.toDart;
  } catch (_) {
    return null;
  }
}

/// Digit-focused OCR (PSM 8 + whitelist) — used for answer validation.
Future<String?> recognizeHandwritingAnswer(
    List<List<Offset>> pointGroups, int w, int h) async {
  final dataUrl = _drawToDataUrl(pointGroups, w, h);
  try {
    final jsResult = await _callTesseractAnswer(dataUrl.toJS).toDart;
    return jsResult.toDart;
  } catch (_) {
    return null;
  }
}
