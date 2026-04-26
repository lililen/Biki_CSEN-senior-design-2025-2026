import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';


void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MathHandwritingPage(),
  ));
}

const _words = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight',
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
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


class MnistRecognizer {
  Interpreter? _interpreter;

  Future<void> load() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model/mnist.tflite');
    } catch (_) {
      _interpreter = null; 
    }
  }

  bool get isLoaded => _interpreter != null;

  /// Recognize a single digit from a 28×28 float32 input (white digit on black, 0–1)
  int? recognize(List<List<List<List<double>>>> input) {
    if (_interpreter == null) return null;
    // Output shape: [1, 10]
    final output = List.generate(1, (_) => List<double>.filled(10, 0));
    _interpreter!.run(input, output);
    int best = 0;
    for (int i = 1; i < 10; i++) {
      if (output[0][i] > output[0][best]) best = i;
    }
    return best;
  }

  void close() => _interpreter?.close();
}

// Canvas painter
class DrawingPainter extends CustomPainter {
  final List<Stroke> strokes;
  DrawingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    // Black background
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (final pt in stroke.points.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(DrawingPainter old) => true;
}


Future<Uint8List> renderToPixels(
    List<Stroke> strokes, int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  DrawingPainter(strokes).paint(canvas, Size(width.toDouble(), height.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return byteData!.buffer.asUint8List();
}

List<bool> inkColumns(Uint8List rgba, int width, int height) {
  final cols = List<bool>.filled(width, false);
  for (int x = 0; x < width; x++) {
    for (int y = 0; y < height; y++) {
      final i = (y * width + x) * 4;
      if (rgba[i] > 30) {
        cols[x] = true;
        break;
      }
    }
  }
  return cols;
}

class Segment {
  final int x1, x2;
  Segment(this.x1, this.x2);
  int get width => x2 - x1;
}

List<Segment> findSegments(List<bool> cols, int width,
    {int minGap = 25, int minWidth = 8}) {
  final segs = <Segment>[];
  int start = -1;
  for (int x = 0; x <= width; x++) {
    final ink = x < width && cols[x];
    if (ink && start == -1) {
      start = x;
    }
    if (!ink && start != -1) {
      // measure gap
      int gapEnd = x;
      while (gapEnd < width && !cols[gapEnd]) {
        gapEnd++;
      }
      if (gapEnd - x >= minGap || gapEnd >= width) {
        final seg = Segment(start, x - 1);
        if (seg.width > minWidth) segs.add(seg);
        start = -1;
      }
    }
  }
  return segs;
}

List<List<List<List<double>>>> segToTensor(
    Uint8List rgba, int canvasW, int canvasH, Segment seg) {
  // Find y bounding box within segment
  int minY = canvasH, maxY = 0;
  for (int y = 0; y < canvasH; y++) {
    for (int x = seg.x1; x <= seg.x2; x++) {
      final i = (y * canvasW + x) * 4;
      if (rgba[i] > 30) {
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (minY > maxY) {
    // no ink — return zeros
    return List.generate(1, (_) =>
        List.generate(28, (_) => List.generate(28, (_) => [0.0])));
  }

  const pad = 4;
  final cropX = seg.x1;
  final cropY = max(0, minY - pad);
  final cropW = seg.x2 - seg.x1 + 1;
  final cropH = max(maxY - minY + pad * 2, 1);

  // Build 28×28 image using nearest-neighbor scaling
  final tensor = List.generate(
      1,
      (_) => List.generate(
          28,
          (row) => List.generate(28, (col) {
                // map 28×28 → crop region (2px padding on each side → 24×24 content)
                final srcX =
                    cropX + ((col - 2) * cropW / 24).round().clamp(0, cropW - 1);
                final srcY =
                    cropY + ((row - 2) * cropH / 24).round().clamp(0, cropH - 1);
                if (col < 2 || col > 25 || row < 2 || row > 25) return [0.0];
                final idx = (srcY * canvasW + srcX) * 4;
                return [rgba[idx] / 255.0];
              })));
  return tensor;
}

// Main page

class MathHandwritingPage extends StatefulWidget {
  const MathHandwritingPage({super.key});

  @override
  State<MathHandwritingPage> createState() => _MathHandwritingPageState();
}

class _MathHandwritingPageState extends State<MathHandwritingPage> {
  // Canvas size — fixed logical pixels, scaled by device
  static const double canvasW = 600;
  static const double canvasH = 200;

  final _recognizer = MnistRecognizer();
  bool _modelLoaded = false;
  bool _loading = true;

  List<Round> _rounds = [];
  int _cur = 0;
  Phase _phase = Phase.expression;
  int _tries = 0;
  bool _busy = false;

  final List<Stroke> _strokes = [];
  Stroke? _currentStroke;

  String? _hintMsg;
  String? _okMsg;
  String? _readMsg;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _recognizer.load();
    _rounds = generateRounds();
    setState(() {
      _modelLoaded = _recognizer.isLoaded;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _recognizer.close();
    super.dispose();
  }

  void _onPanStart(DragStartDetails d) {
    _currentStroke = Stroke([d.localPosition]);
    setState(() => _strokes.add(_currentStroke!));
  }

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() => _currentStroke?.points.add(d.localPosition));
  }

  void _onPanEnd(DragEndDetails _) => _currentStroke = null;

  void _clear() {
    setState(() {
      _strokes.clear();
      _currentStroke = null;
      _readMsg = null;
    });
  }

  bool get _hasDrawing => _strokes.any((s) => s.points.isNotEmpty);

  // validation 
  Future<({bool ok, String? msg})> _checkExpression() async {
    final round = _rounds[_cur];
    final rgba = await renderToPixels(
        _strokes, canvasW.toInt(), canvasH.toInt());
    final cols = inkColumns(rgba, canvasW.toInt(), canvasH.toInt());
    final segs = findSegments(cols, canvasW.toInt(), minGap: 30);
    final spread = segs.isNotEmpty
        ? (segs.last.x2 - segs.first.x1) / canvasW
        : 0.0;
    if (segs.length < 4 || spread < 0.45) {
      return (
        ok: false,
        msg: 'Draw the full expression: ${round.a} ${round.op} ${round.b} = ?'
      );
    }
    return (ok: true, msg: null);
  }

  Future<({bool ok, String? msg})> _checkAnswer() async {
    final round = _rounds[_cur];
    final expected = '${round.result}';
    final nDigits = expected.length;

    final rgba = await renderToPixels(
        _strokes, canvasW.toInt(), canvasH.toInt());
    final cols = inkColumns(rgba, canvasW.toInt(), canvasH.toInt());
    final segs = findSegments(cols, canvasW.toInt(), minGap: 28);

    if (segs.isEmpty) {
      return (ok: false, msg: 'Nothing detected — draw bigger!');
    }
    if (segs.length != nDigits) {
      return (
        ok: false,
        msg:
            'I see ${segs.length} digit${segs.length != 1 ? 's' : ''} — '
            'the answer ${round.result} has $nDigits'
      );
    }

    if (!_modelLoaded) {
      return (ok: true, msg: null);
    }

    // recognize each digit
    String read = '';
    for (final seg in segs) {
      final tensor = segToTensor(rgba, canvasW.toInt(), canvasH.toInt(), seg);
      final digit = _recognizer.recognize(tensor);
      if (digit == null) {
        return (ok: false, msg: 'Could not read — draw more clearly');
      }
      read += '$digit';
    }

    setState(() => _readMsg = 'I read: $read');

    if (read == expected) return (ok: true, msg: null);
    return (
      ok: false,
      msg: 'I read "$read" but the answer is ${round.result} — try again!'
    );
  }

  //  Submit 
  Future<void> _submit() async {
    if (_busy) return;
    if (!_hasDrawing) {
      setState(() => _hintMsg = 'Draw something first!');
      return;
    }
    final round = _rounds[_cur];

    // 3 tries used -> just advance
    if (_tries >= 3) {
      if (_phase == Phase.expression) {
        setState(() {
          _phase = Phase.answer;
          _tries = 0;
          _hintMsg = null;
          _okMsg = null;
          _readMsg = null;
        });
        _clear();
      } else if (_phase == Phase.answer) {
        setState(() {
          _phase = Phase.copy;
          _tries = 0;
          _hintMsg = null;
          _okMsg = null;
          _readMsg = null;
        });
        _clear();
      } else {
        _next();
      }
      return;
    }

    setState(() => _busy = true);

    late ({bool ok, String? msg}) result;
    try {
      if (_phase == Phase.expression) {
        result = await _checkExpression();
      } else {
        result = await _checkAnswer();
      }
    } catch (_) {
      result = (ok: false, msg: 'Error — try again');
    }

    setState(() => _busy = false);

    if (result.ok) {
      if (_phase == Phase.expression) {
        setState(() {
          _okMsg = 'Expression correct! Now write just the answer.';
          _hintMsg = null;
        });
        await Future.delayed(const Duration(milliseconds: 1400));
        setState(() {
          _phase = Phase.answer;
          _tries = 0;
          _okMsg = null;
          _readMsg = null;
        });
        _clear();
      } else if (_phase == Phase.answer) {
        setState(() {
          _okMsg = 'Correct! ${round.a} ${round.op} ${round.b} = ${round.result} ✓';
          _hintMsg = null;
        });
        await Future.delayed(const Duration(milliseconds: 1400));
        _next();
      } else {
        setState(() {
          _okMsg = '${round.result} — correct!';
          _hintMsg = null;
        });
        await Future.delayed(const Duration(milliseconds: 1400));
        _next();
      }
    } else {
      setState(() => _tries++);
      if (_tries >= 3) {
        if (_phase == Phase.expression) {
          setState(() => _hintMsg =
              'Copy this: ${round.a} ${round.op} ${round.b} = ?');
        } else if (_phase == Phase.answer) {
          // reveal answer word, shift to copy phase
          await Future.delayed(Duration.zero);
          setState(() {
            _phase = Phase.copy;
            _tries = 0;
            _hintMsg =
                'The answer is ${round.result}. Draw the number ${round.result}';
            _okMsg = null;
          });
          _clear();
          return;
        } else {
          setState(() => _hintMsg = 'Copy and draw: ${round.result}');
        }
      } else {
        setState(() {
          _hintMsg = result.msg ?? 'Not quite — try again (${3 - _tries} left)';
          _okMsg = null;
        });
      }
    }
  }

  void _next() {
    _cur++;
    if (_cur >= 10) {
      setState(() {
        _phase = Phase.expression; // triggers done screen via _cur >= 10
      });
      return;
    }
    setState(() {
      _phase = Phase.expression;
      _tries = 0;
      _hintMsg = null;
      _okMsg = null;
      _readMsg = null;
    });
    _clear();
  }

  void _restart() {
    setState(() {
      _rounds = generateRounds();
      _cur = 0;
      _phase = Phase.expression;
      _tries = 0;
      _hintMsg = null;
      _okMsg = null;
      _readMsg = null;
    });
    _clear();
  }

  // build helpers 
  String get _exprBig {
    if (_cur >= 10) return '';
    final r = _rounds[_cur];
    if (_phase == Phase.expression) {
      return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ?';
    } else if (_phase == Phase.answer) {
      if (_tries >= 3) {
        return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ${numToWord(r.result)}';
      }
      return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ?';
    } else {
      return '${numToWord(r.a)} ${r.op} ${numToWord(r.b)} = ${numToWord(r.result)}';
    }
  }

  String get _exprSub {
    if (_cur >= 10) return '';
    final r = _rounds[_cur];
    if (_phase == Phase.expression) {
      if (_tries >= 3) return 'Copy this: ${r.a} ${r.op} ${r.b} = ?';
      return 'Draw: ${r.a} ${r.op} ${r.b} = ?';
    } else if (_phase == Phase.answer) {
      if (_tries >= 3) return 'The answer is ${r.result}. Draw the number ${r.result}';
      return 'What is ${r.a} ${r.op} ${r.b}? Draw only the number';
    } else {
      if (_tries >= 3) return 'Copy and draw: ${r.result}';
      return 'Draw the number ${r.result}';
    }
  }

  String get _phaseLabel {
    switch (_phase) {
      case Phase.expression:
        return 'Step 1: Write the full expression';
      case Phase.answer:
        return 'Step 2: Write just the answer';
      case Phase.copy:
        return 'Step 2b: Write the number';
    }
  }

  bool get _copyMode => _tries >= 3;


  @override
  Widget build(BuildContext context) {
    if (_loading) return _buildLoading();
    if (_cur >= 10) return _buildDone();
    return _buildGame();
  }

  Widget _buildLoading() {
    return const Scaffold(
      backgroundColor: Color(0xFFF8F8F6),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('✏️', style: TextStyle(fontSize: 32)),
            SizedBox(height: 12),
            Text('Loading digit recognizer…',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildDone() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            const Text('All done!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            const Text('You finished all 10 rounds. Great work!',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            _primaryButton('Play again', _restart),
          ],
        ),
      ),
    );
  }

  Widget _buildGame() {
    final r = _rounds[_cur];
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Round 
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Round ${_cur + 1} of 10',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 10),

              // progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: _cur / 10,
                  minHeight: 4,
                  backgroundColor: const Color(0xFFE8E8E8),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF5C9E2A)),
                ),
              ),
              const SizedBox(height: 14),

              // Expression display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F1EE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE8E8E4)),
                ),
                child: Column(
                  children: [
                    Text(
                      _exprBig,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'monospace',
                        letterSpacing: 2,
                        color: Color(0xFF1A1A1A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _exprSub,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // hint bar
              if (_hintMsg != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8ED),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0xFFF5D07A)),
                  ),
                  child: Text(_hintMsg!,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF996600))),
                ),

              // ok bar
              if (_okMsg != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FAE8),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0xFFA8D87A)),
                  ),
                  child: Text(_okMsg!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF3A7A00))),
                ),

              // phase label
              Text(
                _phaseLabel,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF555555)),
              ),
              const SizedBox(height: 5),

              // attempt dots
              Row(
                children: [
                  ...[0, 1, 2].map((i) => Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _tries
                              ? const Color(0xFFE04A4A)
                              : const Color(0xFFE0E0E0),
                          border: Border.all(
                            color: i < _tries
                                ? const Color(0xFFE04A4A)
                                : const Color(0xFFCCCCCC),
                          ),
                        ),
                      )),
                  Text(
                    _tries >= 3
                        ? 'Draw to copy, then submit'
                        : '${3 - _tries} ${3 - _tries == 1 ? 'try' : 'tries'} left',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // drawing canvas
              Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _copyMode
                        ? const Color(0xFFF5C04A)
                        : const Color(0xFFD0D0CC),
                    width: _copyMode ? 1.5 : 1,
                    // dashed border not natively supported; use solid amber for copy mode
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: GestureDetector(
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: CustomPaint(
                      painter: DrawingPainter(_strokes),
                      size: const Size(canvasW, canvasH),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // read row
              if (_readMsg != null)
                Center(
                  child: Text(
                    _readMsg!,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontFamily: 'monospace'),
                  ),
                ),
              const SizedBox(height: 6),

              // buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _clear,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        side: const BorderSide(color: Color(0xFFD0D0CC)),
                      ),
                      child: const Text('Clear',
                          style: TextStyle(
                              fontSize: 14, color: Color(0xFF1A1A1A))),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _primaryButton(
                    _busy ? 'Reading…' : 'Check ↗',
                    _busy ? null : _submit,
                  )),
                ],
              ),

              // model status hint
              if (!_modelLoaded)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Recognizer not loaded — using segment count only',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE8F0FB),
        foregroundColor: const Color(0xFF2060C0),
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFFB8D0F0)),
        ),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    );
  }
}
