import 'dart:js' as js;
import 'package:flutter/material.dart';
import '/pages/HomePage.dart'; 

class FlashcardPage extends StatefulWidget {
  const FlashcardPage({super.key});

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {
  final TextEditingController controller = TextEditingController(
    text: ["above", "add", "addend", "alike", "attribute", "behind", "below", "beside", "between", "bigger", "by", "category", "circle", "classify", "compare", "compose", "cone", "count", "count back", "count on", "cube", "curve", "curved surface", "cylinder", "data", "decompose", "difference", "different", "digit", "equal", "equation", "expression", "fewer", "five frame", "first", "flat", "flat surface", "graph", "greater than", "heavier", "height", "hexagon", "in front of", "larger", "length", "less", "less than", "lighter", "longer", "make ten", "match", "minus", "more", "next to", "number", "number pair", "numeral", "object", "plus", "quantity", "rectangle", "row", "same", "shorter", "side", "size", "smaller", "solid", "sort", "sphere", "square", "subtract", "sum", "take away", "taller", "ten", "ten frame", "three-dimensional", "triangle", "two-dimensional", "vertex", "weight", "zero"].join("\n"),
  );

  List<_WordItem> queue = [];
  _WordItem? current;
  int rounds = 0;
  String status = "Enter words then press 'Start'.";
  bool started = false;

  String _normalize(String s) {
    final lower = s.toLowerCase().trim();
    final cleaned = lower.replaceAll(
      RegExp(r"""[.,!?;:"'()\[\]{}\\/\-_]"""),
      " ",
    );
    return cleaned.replaceAll(RegExp(r"\s+"), " ").trim();
  }

  void startGame() {
    final words = controller.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    setState(() {
      queue = words.map((w) => _WordItem(word: w)).toList();
      rounds = 0;
      current = null;
      started = true;
      status = "Game started.";
    });

    _nextCard();
  }

  void _nextCard() {
    if (queue.isEmpty) {
      setState(() {
        current = null;
        status = "All words completed!";
      });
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

    if (said.isEmpty) {
      setState(() => status = "I didn't catch that. Try again.");
      return;
    }

    if (said == target) {
      setState(() => status = 'Correct! You said: "$transcript"');
      _nextCard();
      return;
    }

    current!.triesLeft -= 1;

    if (current!.triesLeft > 0) {
      setState(() {
        status =
            'Not quite.\nYou said: "$transcript"\nTry again (${current!.triesLeft} left).';
      });
      speak(current!.word);
    } else {
      final missed = current!;
      missed.triesLeft = 3;
      queue.add(missed);

      setState(() {
        status = '3 tries used. "${missed.word}" will repeat later.';
      });
      _nextCard();
    }
  }

  // Web Speech — same as flashcard_page.dart (works via index.html JS globals)
  void listenOnce() {
    if (current == null) return;

    js.context['onSpeechResult'] = (dynamic transcript) {
      _handleAttempt(transcript?.toString() ?? "");
    };

    js.context.callMethod("startListening", ["onSpeechResult"]);
  }

  void speak(String text) {
    js.context.callMethod("speakText", [text]);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

// 0xFF85C2FB
  @override
  Widget build(BuildContext context) {
    final remaining = queue.length + (current != null ? 1 : 0);

    return Scaffold(
      backgroundColor: const Color(0xFF85C2FB),
      appBar: AppBar(
      title: const Text("Flashcards Practice"),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const homePage(showFlashcards: true),
            ),
          );
        },
      ),
    ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Words (one per line):"),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              enabled: !started,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: started ? null : startGame,
              child: const Text("Start"),
            ),
            const SizedBox(height: 24),

            if (started) ...[
              Text("Rounds: $rounds • Remaining: $remaining",
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  current?.word ?? "Done!",
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              if (current != null) ...[
                ElevatedButton(
                  onPressed: listenOnce,
                  child: const Text("Speak"),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => speak(current!.word),
                  child: const Text("Hear Word"),
                ),
                const SizedBox(height: 8),
                Text(
                  "Tries left: ${current!.triesLeft}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
              const SizedBox(height: 16),
            ],

            Expanded(child: SingleChildScrollView(child: Text(status))),
          ],
        ),
      ),
    );
  }
}

class _WordItem {
  final String word;
  int triesLeft;
  _WordItem({required this.word, this.triesLeft = 3});
}