import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import '/pages/HomePage.dart';
import 'package:flutter/material.dart';
// On web: Tesseract.js via dart:html/dart:js; on other platforms: stub returns null.
import 'hw_ocr_stub.dart' if (dart.library.html) 'hw_ocr_web.dart';


// MathHandwritingPage
// • expression phase: student draws the full expression.
//   Validated by ink spread across canvas 
// • answer phase: student draws the number for practice,
//   then taps it from a 0–20 number grid. No pixel OCR needed.


const _words = [
  'zero','one','two','three','four','five','six','seven','eight',
  'nine','ten','eleven','twelve','thirteen','fourteen','fifteen',
  'sixteen','seventeen','eighteen','nineteen','twenty',
];
String numToWord(int n) => n >= 0 && n < _words.length ? _words[n] : '$n';

class Round {
  final int a, b, result;
  final String op;
  Round(this.a, this.b, this.op, this.result);
}

List<Round> generateRounds() {
  final rng = Random();
  final rounds = <Round>[];
  while (rounds.length < 10) {
    final a = rng.nextInt(11);
    final b = rng.nextInt(11);
    final op = rng.nextBool() ? '+' : '-';
    final result = op == '+' ? a + b : a - b;
    if (result >= 0) rounds.add(Round(a, b, op, result));
  }
  return rounds;
}

enum Phase { expression, answer, copy }

class Stroke {
  final List<Offset> points;
  Stroke(this.points);
}

// Painter 
class DrawingPainter extends CustomPainter {
  final List<Stroke> strokes;
  DrawingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.black);
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.points.length < 2) {
        if (stroke.points.isNotEmpty) {
          canvas.drawCircle(stroke.points.first, 9, Paint()..color = Colors.white);
        }
        continue;
      }
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final pt in stroke.points.skip(1)) path.lineTo(pt.dx, pt.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(DrawingPainter old) => true;
}

//  Expression validation (spread check)
Future<Uint8List> _renderToPixels(List<Stroke> strokes, int w, int h) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  DrawingPainter(strokes).paint(canvas, Size(w.toDouble(), h.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final bd = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return bd!.buffer.asUint8List();
}

// Normalise common OCR misrecognitions of digits so the regex has a better chance.
String _normalizeOcr(String text) => text
    .replaceAll(RegExp(r'\s'), '')
    .replaceAll('O', '0').replaceAll('o', '0')
    .replaceAll('l', '1').replaceAll('I', '1').replaceAll('|', '1')
    .replaceAll('S', '5').replaceAll('Z', '2')
    .replaceAll('G', '6').replaceAll('B', '8')
    .replaceAll('g', '9').replaceAll('q', '9');

class _Seg { final int x1, x2; _Seg(this.x1, this.x2); int get w => x2 - x1; }

List<_Seg> _findSegs(Uint8List rgba, int width, int height, {int minGap = 28, int minW = 8}) {
  final cols = List<bool>.filled(width, false);
  for (int x = 0; x < width; x++)
    for (int y = 0; y < height; y++)
      if (rgba[(y * width + x) * 4] > 30) { cols[x] = true; break; }
  final segs = <_Seg>[];
  int start = -1;
  for (int x = 0; x <= width; x++) {
    final ink = x < width && cols[x];
    if (ink && start == -1) start = x;
    if (!ink && start != -1) {
      int ge = x;
      while (ge < width && !cols[ge]) ge++;
      if (ge - x >= minGap || ge >= width) {
        final s = _Seg(start, x - 1);
        if (s.w > minW) segs.add(s);
        start = -1;
      }
    }
  }
  return segs;
}

Future<({bool ok, String? msg})> _checkExpression(
    List<Stroke> strokes, Round r, int cw, int ch) async {
  // Stage 1: quick geometry check — did the student draw enough across the canvas?
  final rgba = await _renderToPixels(strokes, cw, ch);
  final segs = _findSegs(rgba, cw, ch);
  final spread = segs.isNotEmpty ? (segs.last.x2 - segs.first.x1) / cw : 0.0;
  final expectedChars = r.a.toString().length + 1 + r.b.toString().length + 2;
  final minSegs = (expectedChars - 1).clamp(4, 20);
  if (segs.length < minSegs || spread < 0.40) {
    return (ok: false, msg: 'Draw the full expression across the box: ${r.a} ${r.op} ${r.b} = ?');
  }

  // Stage 2: OCR via Tesseract.js simple API. Only reject when BOTH operands are
  // clearly wrong; a single mismatch is treated as OCR noise (e.g. '3' → 'B' → '8').
  try {
    final pointGroups = strokes.map((s) => s.points).toList();
    final rawText = await recognizeHandwriting(pointGroups, cw, ch);
    // null or empty → OCR unavailable / model still loading → pass through.
    if (rawText == null || rawText.trim().isEmpty) return (ok: true, msg: null);

    final normalized = _normalizeOcr(rawText);
    final escapedOp = RegExp.escape(r.op); // '+' → '\+', '-' → '\-'
    final match = RegExp('(\\d+)$escapedOp(\\d+)').firstMatch(normalized);

    // No clear pattern extracted → pass through.
    if (match == null) return (ok: true, msg: null);

    final writtenA = int.tryParse(match.group(1) ?? '');
    final writtenB = int.tryParse(match.group(2) ?? '');
    final aWrong = writtenA != null && writtenA != r.a;
    final bWrong = writtenB != null && writtenB != r.b;
    // Require BOTH operands to be wrong before rejecting. A single wrong digit
    // is more likely an OCR misread of a correctly-written character.
    if (aWrong && bWrong) {
      return (ok: false, msg: 'That\'s not right — write: ${r.a} ${r.op} ${r.b} = ?');
    }
    return (ok: true, msg: null);
  } catch (_) {
    return (ok: true, msg: null);
  }
}

// Page
class MathHandwritingPage extends StatefulWidget {
  const MathHandwritingPage({super.key});
  @override
  State<MathHandwritingPage> createState() => _MathHandwritingPageState();
}

class _MathHandwritingPageState extends State<MathHandwritingPage> {
  final _canvasKey = GlobalKey();

  Size get _canvasSize {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.size ?? const Size(600, 200);
  }
  int get _cw => _canvasSize.width.toInt().clamp(100, 4000);
  int get _ch => _canvasSize.height.toInt().clamp(50, 2000);

  List<Round> _rounds = [];
  int _cur = 0;
  Phase _phase = Phase.expression;
  int _tries = 0;
  bool _busy = false;
  bool _drawnAnswer = false;
  int? _tappedAnswer; // the number the student tapped (declared intent)

  final List<Stroke> _strokes = [];
  Stroke? _currentStroke;
  String? _hintMsg;
  String? _okMsg;

  @override
  void initState() { super.initState(); _rounds = generateRounds(); }

  void _onPanStart(DragStartDetails d) {
    _currentStroke = Stroke([d.localPosition]);
    setState(() {
      _strokes.add(_currentStroke!);
      if (_phase != Phase.expression) _drawnAnswer = true;
    });
  }
  void _onPanUpdate(DragUpdateDetails d) => setState(() => _currentStroke?.points.add(d.localPosition));
  void _onPanEnd(DragEndDetails _) => _currentStroke = null;
  void _clear() => setState(() { _strokes.clear(); _currentStroke = null; _drawnAnswer = false; });
  bool get _hasDrawing => _strokes.any((s) => s.points.isNotEmpty);

  // expression submission button
  Future<void> _submitExpression() async {
    if (_busy) return;
    if (!_hasDrawing) { setState(() => _hintMsg = 'Draw something first!'); return; }
    final round = _rounds[_cur];

    if (_tries >= 3) {
      setState(() { _phase = Phase.answer; _tries = 0; _hintMsg = null; _okMsg = null; _drawnAnswer = false; _tappedAnswer = null; });
      _clear(); return;
    }

    setState(() { _busy = true; _hintMsg = null; });
    final result = await _checkExpression(_strokes, round, _cw, _ch);
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.ok) {
      setState(() => _okMsg = 'Expression correct! Now draw the answer below.');
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      setState(() { _phase = Phase.answer; _tries = 0; _okMsg = null; _drawnAnswer = false; });
      _clear();
    } else {
      setState(() {
        _tries++;
        _hintMsg = _tries >= 3
            ? 'Copy this: ${round.a} ${round.op} ${round.b} = ?'
            : result.msg ?? 'Spread it out more! (${3 - _tries} left)';
      });
    }
  }

  // number tap button
  // flow: tap to declare answer -> draw that number to confirm -> both must match
  void _onNumberTapped(int tapped) {
    final round = _rounds[_cur];
    if (_tries >= 3) { _next(); return; }

    if (_tappedAnswer == null) {
      // student declares their answer by tapping
      setState(() {
        _tappedAnswer = tapped;
        _hintMsg = null;
        if (tapped == round.result) {
          _hintMsg = 'Good — now draw the number $tapped on the canvas to confirm!';
        } else {
          // If wrong tap -> count as a try, ask to try again
          _tries++;
          _tappedAnswer = null;
          if (_tries >= 3) {
            _phase = Phase.copy;
            _hintMsg = 'The answer is ${round.result}. Tap ${round.result}, then draw it.';
          } else {
            _hintMsg = '$tapped is not right — try again! (${3 - _tries} left)';
          }
        }
      });
    } else {
      // already tapped-> re-tapping changes the declared answer
      setState(() {
        _tappedAnswer = tapped;
        _drawnAnswer = false;
        _hintMsg = tapped == round.result
            ? 'Good — now draw the number $tapped to confirm!'
            : null;
      });
      _clear();
    }
  }

  // 'Confirm drawing' button logic
  Future<void> _confirmDrawing() async {
    final round = _rounds[_cur];
    if (!_drawnAnswer) {
      setState(() => _hintMsg = 'Draw the number ${_tappedAnswer ?? round.result} first!');
      return;
    }
    if (_tappedAnswer == null) {
      setState(() => _hintMsg = 'Tap your answer in the grid first!');
      return;
    }
    if (_tries >= 3) { _next(); return; }

    if (_tappedAnswer == round.result) {
      setState(() { _busy = true; _hintMsg = null; });

      // Stage 1: segment count — catches single digit drawn for a two-digit answer.
      final rgba = await _renderToPixels(_strokes, _cw, _ch);
      if (!mounted) return;
      final segs = _findSegs(rgba, _cw, _ch, minGap: 15, minW: 6);
      final expectedDigits = round.result.toString().length; // 1 for 0–9, 2 for 10–20
      if (segs.length < expectedDigits) {
        setState(() { _busy = false; _hintMsg = 'Make sure to draw all digits of ${round.result} clearly!'; });
        return;
      }

      // Stage 2: OCR — catches wrong numbers (e.g. "2" drawn for answer "3").
      // Uses digit-focused OCR (PSM 8 + whitelist) for better single-digit accuracy.
      // Extracts any digit sequence from OCR output; only rejects if a specific
      // different number is confidently read.
      final pointGroups = _strokes.map((s) => s.points).toList();
      final rawText = await recognizeHandwritingAnswer(pointGroups, _cw, _ch);
      if (!mounted) return;
      setState(() => _busy = false);

      if (rawText != null && rawText.trim().isNotEmpty) {
        final normalized = _normalizeOcr(rawText);
        final match = RegExp(r'\d+').firstMatch(normalized);
        if (match != null) {
          final parsed = int.tryParse(match.group(0)!);
          if (parsed != null && parsed != round.result) {
            setState(() => _hintMsg = 'You drew $parsed — the answer is ${round.result}. Try again!');
            return;
          }
        }
      }

      // Both tap and drawing confirmed -> correct!
      setState(() { _okMsg = 'Correct! ${round.a} ${round.op} ${round.b} = ${round.result} ✓'; _hintMsg = null; });
      Future.delayed(const Duration(milliseconds: 1300), () { if (mounted) _next(); });
    } else {
      // safety net for wrong taps
      setState(() { _tries++; _tappedAnswer = null; _hintMsg = 'Try again! (${3 - _tries} left)'; _okMsg = null; });
      _clear();
    }
  }

  void _next() {
    _cur++;
    setState(() { _phase = Phase.expression; _tries = 0; _hintMsg = null; _okMsg = null; _drawnAnswer = false; _tappedAnswer = null; });
    _clear();
  }

  void _restart() {
    setState(() { _rounds = generateRounds(); _cur = 0; _phase = Phase.expression; _tries = 0; _hintMsg = null; _okMsg = null; _drawnAnswer = false; _tappedAnswer = null; });
    _clear();
  }

  String get _exprBig {
    if (_cur >= 10) return '';
    final r = _rounds[_cur];
    if (_phase == Phase.expression) return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ?';
    if (_phase == Phase.answer && _tries < 3) return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ?';
    return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ${numToWord(r.result)}';
  }

  String get _exprSub {
    if (_cur >= 10) return '';
    final r = _rounds[_cur];
    if (_phase == Phase.expression) return _tries >= 3 ? 'Copy: ${r.a} ${r.op} ${r.b} = ?' : 'Draw: ${r.a} ${r.op} ${r.b} = ?';
    if (_phase == Phase.copy) {
      if (_tappedAnswer == null) return 'Tap ${r.result} in the grid below first';
      return _drawnAnswer ? 'Now tap Confirm to check!' : 'Now draw the number ${_tappedAnswer}!';
    }
    if (_tappedAnswer == null) return 'Tap your answer in the grid below';
    if (!_drawnAnswer) return 'Now draw the number ${_tappedAnswer} on the canvas!';
    return 'Tap Confirm when your drawing is ready!';
  }

  String get _phaseLabel {
    switch (_phase) {
      case Phase.expression: return 'Step 1: Write the full expression';
      case Phase.answer:     return 'Step 2: Tap your answer, then draw it to confirm';
      case Phase.copy:       return 'Step 2b: Draw and tap the number';
    }
  }

  @override
  Widget build(BuildContext context) => _cur >= 10 ? _done() : _game();

  Widget _done() => Scaffold(
    backgroundColor: const Color(0xFF6495ED),
    //appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Math Activity')),
    appBar: AppBar(
      backgroundColor: Colors.transparent, 
      elevation: 0, 
      title: const Text('Math Activity'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (context) => const homePage()),
          );
        },
      ),
    ),
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🎉', style: TextStyle(fontSize: 52)),
      const SizedBox(height: 12),
      const Text('All done!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      const Text('You finished all 10 rounds!', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 24),
      _pBtn('Play again', _restart),
    ])),
  );

  Widget _game() {
    final r = _rounds[_cur];
    final copyMode = _tries >= 3;
    final showPad = _phase != Phase.expression;

    return Scaffold(
      // backgroundColor: const ui.Color.fromARGB(255, 161, 195, 255),
      //appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Math Activity')),
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        title: const Text('Math Activity'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (context) => const homePage()),
            );
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFF6495ED)), borderRadius: BorderRadius.circular(20)),
              child: Text('Round ${_cur + 1} of 10', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ),
            const SizedBox(height: 8),

            // progress bar
            ClipRRect(borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(value: _cur / 10, minHeight: 4,
                backgroundColor: const Color(0xFFE8E8E8),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF5C9E2A)))),
            const SizedBox(height: 14),

            // expression box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(color: const Color(0xFFF2F1EE), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE8E8E4))),
              child: Column(children: [
                Text(_exprBig, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500, fontFamily: 'monospace', letterSpacing: 2, color: Color(0xFF1A1A1A))),
                const SizedBox(height: 5),
                Text(_exprSub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ]),
            ),
            const SizedBox(height: 10),

            // hint
            if (_hintMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: const Color(0xFFFFF8ED), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFF5D07A))),
                child: Text(_hintMsg!, style: const TextStyle(fontSize: 13, color: Color(0xFF996600))),
              ),

            // ok
            if (_okMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: const Color(0xFFF0FAE8), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFA8D87A))),
                child: Text(_okMsg!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF3A7A00))),
              ),

            // phase label
            Text(_phaseLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF555555))),
            const SizedBox(height: 5),

          
            Row(children: [
              ...[0, 1, 2].map((i) => Container(
                width: 10, height: 10, margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(shape: BoxShape.circle,
                  color: i < _tries ? const Color(0xFFE04A4A) : const Color(0xFFE0E0E0),
                  border: Border.all(color: i < _tries ? const Color(0xFFE04A4A) : const Color(0xFF6495ED))),
              )),
              Text(_tries >= 3 ? 'Draw to copy, then tap' : '${3 - _tries} ${3 - _tries == 1 ? 'try' : 'tries'} left',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
            const SizedBox(height: 8),

            // canvas
            Container(
              key: _canvasKey,
              width: double.infinity, height: 180,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: copyMode ? const Color(0xFFF5C04A) : const Color(0xFFD0D0CC), width: copyMode ? 2 : 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: GestureDetector(
                  onPanStart: _onPanStart, onPanUpdate: _onPanUpdate, onPanEnd: _onPanEnd,
                  child: CustomPaint(painter: DrawingPainter(_strokes), child: const SizedBox.expand()),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // buttons
            if (!showPad)
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: _clear,
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: Color(0xFFD0D0CC))),
                  child: const Text('Clear', style: TextStyle(fontSize: 14, color: Color(0xFF1A1A1A))),
                )),
                const SizedBox(width: 8),
                Expanded(child: _pBtn(_busy ? 'Checking…' : 'Check ↗', _busy ? null : _submitExpression)),
              ]),

            if (showPad) ...[
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: _clear,
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: Color(0xFFD0D0CC))),
                  child: const Text('Clear', style: TextStyle(fontSize: 14, color: Color(0xFF1A1A1A))),
                )),
                const SizedBox(width: 8),
                Expanded(child: _pBtn(
                  _busy ? 'Checking…' : 'Confirm ✓',
                  (_tappedAnswer != null && _drawnAnswer && !_busy) ? () { _confirmDrawing(); } : null,
                )),
              ]),
              const SizedBox(height: 16),
              // Show selected answer chip
              if (_tappedAnswer != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0FB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFB8D0F0)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.touch_app, size: 16, color: Color(0xFF2060C0)),
                    const SizedBox(width: 6),
                    Text('You tapped: ${_tappedAnswer} — now draw it above, then tap Confirm',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF2060C0))),
                  ]),
                ),
              const Text('Tap your answer:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF555555))),
              const SizedBox(height: 8),
              _numberGrid(r),
            ],

            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _numberGrid(Round r) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: List.generate(21, (n) {
        final isCorrectAnswer = n == r.result;
        final isTapped = n == _tappedAnswer;
        final copyHighlight = isCorrectAnswer && _tries >= 3; // show answer after 3 fails
        Color bgColor = Colors.white;
        Color borderColor = const Color(0xFFD0D0CC);
        double borderWidth = 1;
        Color textColor = const Color(0xFF1A1A1A);
        if (copyHighlight) {
          bgColor = const Color(0xFFE8F8D0);
          borderColor = const Color(0xFF5C9E2A);
          borderWidth = 2;
          textColor = const Color(0xFF3A7A00);
        } else if (isTapped) {
          bgColor = const Color(0xFFE8F0FB);
          borderColor = const Color(0xFF2060C0);
          borderWidth = 2;
          textColor = const Color(0xFF2060C0);
        }
        return GestureDetector(
          onTap: () => _onNumberTapped(n),
          child: Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: borderWidth),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))],
            ),
            child: Center(child: Text('$n',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor))),
          ),
        );
      }),
    );
  }

  Widget _pBtn(String label, VoidCallback? onPressed) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFE8F0FB), foregroundColor: const Color(0xFF2060C0),
      elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xFFB8D0F0))),
    ),
    child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
  );
}