import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';

class Flashcards extends StatefulWidget {
  const Flashcards({super.key});

  @override
  State<Flashcards> createState() => _FlashcardsState();
}

class _FlashcardsState extends State<Flashcards> {
  final FlutterTts flutterTts = FlutterTts();
  final translator = GoogleTranslator();
  int _currentIndex = 0;
  bool _isEnglish = true;

  final List<Map<String, String>> _flashcards = [
    {"vocab": "Above. Under", "image": "assets/images/comparisons-01.png"},
    {"vocab": "Outside. Inside", "image": "assets/images/comparisons-02.png"},
    {"vocab": "Many. Few", "image": "assets/images/comparisons-03.png"},
    {"vocab": "Less. More", "image": "assets/images/comparisons-04.png"},
    {"vocab": "Small. Big", "image": "assets/images/comparisons-05.png"},
    {"vocab": "Long. Short", "image": "assets/images/comparisons-06.png"},
  ];

  @override
  void initState() {
    super.initState();
    _flashcards.shuffle(); 
    _initTts();
  }

  void _initTts() async {
    await flutterTts.setPitch(1.0);
    // await flutterTts.setBrightness(1.0);
    await flutterTts.setSpeechRate(0.3);
    _speakWord(_flashcards[_currentIndex]['vocab']!);
  }

  void _speakWord(String text) async {
    if (!_isEnglish) {
      try {
        var translation = await translator.translate(text, to: 'es');
        await flutterTts.setLanguage("es-ES");
        await flutterTts.speak(translation.text);
      } catch (e) {
        debugPrint("Error: $e");
      }
    } else {
      await flutterTts.setLanguage("en-US");
      await flutterTts.speak(text);
    }
  }

  void showNextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _flashcards.length;
    });
    _speakWord(_flashcards[_currentIndex]['vocab']!);
  }

  void showPreviousCard() {
    setState(() {
      _currentIndex = (_currentIndex - 1 + _flashcards.length) % _flashcards.length;
    });
    _speakWord(_flashcards[_currentIndex]['vocab']!);
  }

  void shuffleDeck() {
    setState(() {
      _flashcards.shuffle();
      _currentIndex = 0;
    });
    _speakWord(_flashcards[_currentIndex]['vocab']!);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Deck Shuffled!"), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = (_currentIndex + 1) / _flashcards.length;

    // We define a standard button size to keep everything uniform
    final Size primaryButtonSize = const Size(110, 60);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Biki Flashcards"),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Progress Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50.0, vertical: 10),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[300],
                      color: Colors.green,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 5),
                    Text("Card ${_currentIndex + 1} of ${_flashcards.length}", 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              // 2. Main Flashcard
              SizedBox(
                width: 400, 
                height: 420,
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Image.asset(
                            _flashcards[_currentIndex]['image']!,
                            fit: BoxFit.contain, 
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          _flashcards[_currentIndex]['vocab']!,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 3. Navigation & Shuffle Row
              // Put shuffle right next to Next button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: showPreviousCard,
                    style: OutlinedButton.styleFrom(
                      minimumSize: primaryButtonSize,
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    child: const Text("PREV"),
                  ),
                  const SizedBox(width: 15),
                  OutlinedButton(
                    onPressed: showNextCard,
                    style: OutlinedButton.styleFrom(
                      minimumSize: primaryButtonSize,
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    child: const Text("NEXT"),
                  ),
                  const SizedBox(width: 15),
                  // Shuffle Button (Sized to match)
                  OutlinedButton(
                    onPressed: shuffleDeck,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(60, 60), // Square button to fit in row
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.shuffle, color: Colors.black),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 4. Utility Buttons (Now same height as nav buttons)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => _speakWord(_flashcards[_currentIndex]['vocab']!),
                    style: OutlinedButton.styleFrom(
                      minimumSize: primaryButtonSize,
                      backgroundColor: Colors.grey[50],
                    ),
                    child: Image.asset('assets/components/repeat.png', width: 40),
                  ),
                  const SizedBox(width: 20),
                  OutlinedButton(
                    onPressed: () {
                      setState(() => _isEnglish = !_isEnglish);
                      _speakWord(_flashcards[_currentIndex]['vocab']!);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: primaryButtonSize,
                      backgroundColor: Colors.grey[50],
                    ),
                    child: Image.asset('assets/components/Translate.png', width: 40),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}