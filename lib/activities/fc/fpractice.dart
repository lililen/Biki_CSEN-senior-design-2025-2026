import 'dart:js' as js;
import 'package:flutter/material.dart';
import '/pages/HomePage.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  final TextEditingController controller = TextEditingController(
    text: ["plus", "minus", "circle", "add", "subtraction"].join("\n"),
  );

  List<_WordItem> queue = [];
  _WordItem? current;
  int rounds = 0;
  String status = "Enter words then press 'Start'.";
  bool started = false;

  String _normalize(String s) {
    return s.toLowerCase().trim().replaceAll(RegExp(r"""[.,!?;:"'()\[\]{}\\/\-_]"""), " ").replaceAll(RegExp(r"\s+"), " ").trim();
  }

  void startGame() {
    final words = controller.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    setState(() {
      queue = words.map((w) => _WordItem(word: w)).toList();
      rounds = 0;
      started = true;
    });
    _nextCard();
  }

  void _nextCard() {
    if (queue.isEmpty) {
      setState(() { current = null; status = "All words completed!"; });
      return;
    }
    setState(() {
      current = queue.removeAt(0);
      rounds += 1;
      status = 'Say: "${current!.word}"';
    });
  }

  void _handleAttempt(String transcript) {
    if (current == null) return;
    final said = _normalize(transcript);
    final target = _normalize(current!.word);

    if (said == target) {
      setState(() => status = 'Correct! You said: "$transcript"');
      _nextCard();
    } else {
      current!.triesLeft -= 1;
      if (current!.triesLeft > 0) {
        setState(() => status = 'Not quite. Try again (${current!.triesLeft} left).');
        speak(current!.word);
      } else {
        final missed = current!;
        missed.triesLeft = 3;
        queue.add(missed);
        _nextCard();
      }
    }
  }

  void listenOnce() {
    js.context['onSpeechResult'] = (dynamic transcript) => _handleAttempt(transcript?.toString() ?? "");
    js.context.callMethod("startListening", ["onSpeechResult"]);
  }

  void speak(String text) => js.context.callMethod("speakText", [text]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6495ED), // Cornflower Blue
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  if (!started) ...[
                    TextField(controller: controller, maxLines: 3, decoration: const InputDecoration(fillColor: Colors.white, filled: true)),
                    const SizedBox(height: 10),
                    ElevatedButton(onPressed: startGame, child: const Text("Start Practice")),
                  ],
                  if (started) ...[
                    Text("Rounds: $rounds • Remaining: ${queue.length + (current != null ? 1 : 0)}", style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 50),
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text(current?.word ?? "Done!", style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 30),
                    if (current != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _actionButton("Listen", listenOnce, Icons.mic),
                          const SizedBox(width: 20),
                          _actionButton("Hear", () => speak(current!.word), Icons.volume_up),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(status, style: const TextStyle(color: Colors.white, fontSize: 18), textAlign: TextAlign.center),
                  ]
                ],
              ),
            ),
            // Biki Home Button
            Positioned(
              bottom: 30,
              left: 30,
              child: GestureDetector(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => homePage())),
                child: Image.asset('assets/images/homeButton.png', width: 90),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback onTap, IconData icon) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFEDB2), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20)),
    );
  }
}

class _WordItem {
  final String word;
  int triesLeft;
  _WordItem({required this.word, this.triesLeft = 3});
}