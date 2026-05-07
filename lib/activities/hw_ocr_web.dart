import 'dart:math' show pi;
import 'dart:ui' show Offset;
import 'dart:js_interop';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

// Calls the callTesseract() wrapper defined in web/index.html.
// Returns a JS Promise that resolves to the recognized text string.
@JS('callTesseract')
external JSPromise<JSString> _callTesseract(JSString dataUrl);

/// Draws [pointGroups] as black strokes on a white HTML canvas (2× size for
/// better OCR accuracy), passes it to Tesseract.js, and returns the raw
/// recognized text, or null if recognition fails.
Future<String?> recognizeHandwriting(
    List<List<Offset>> pointGroups, int w, int h) async {
  const scale = 2;
  final canvas = html.CanvasElement(width: w * scale, height: h * scale);
  final ctx = canvas.context2D;

  // White background — Tesseract works best with dark ink on light paper.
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

  final dataUrl = canvas.toDataUrl('image/png');

  try {
    final jsResult = await _callTesseract(dataUrl.toJS).toDart;
    return jsResult.toDart;
  } catch (_) {
    return null;
  }
}
