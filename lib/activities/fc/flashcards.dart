import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';
import '/pages/HomePage.dart'; 

class Flashcards extends StatefulWidget {
  const Flashcards({super.key});

  @override
  State<Flashcards> createState() => _FlashcardsState();
}

class _FlashcardsState extends State<Flashcards> {
  final FlutterTts flutterTts = FlutterTts();
  final translator = GoogleTranslator();
  
  String? _selectedCategory; 
  int _currentIndex = 0;
  bool _isEnglish = true;

  final List<Map<String, String>> _allCards = [
    // Shapes
    {"vocab": "2D", "image": "assets/images/shapes-2D.png", "type": "Shapes"},
    {"vocab": "3D", "image": "assets/images/shapes-3D.png", "type": "Shapes"},
    {"vocab": "Circle", "image": "assets/images/shapes-circle.png", "type": "Shapes"},
    {"vocab": "Cone", "image": "assets/images/shapes-cone.png", "type": "Shapes"},
    {"vocab": "Cube", "image": "assets/images/shapes-cube.png", "type": "Shapes"},
    {"vocab": "Curve", "image": "assets/images/shapes-curve.png", "type": "Shapes"},
    {"vocab": "Cylinder", "image": "assets/images/shapes-cylinder.png", "type": "Shapes"},
    {"vocab": "Hexagon", "image": "assets/images/shapes-hexagon.png", "type": "Shapes"},
    {"vocab": "Rectangle", "image": "assets/images/shapes-rectangle.png", "type": "Shapes"},
    {"vocab": "Sphere", "image": "assets/images/shapes-sphere.png", "type": "Shapes"},
    {"vocab": "Square", "image": "assets/images/shapes-square.png", "type": "Shapes"},
    {"vocab": "Triangle", "image": "assets/images/shapes-triangle.png", "type": "Shapes"},
    
    // Numbers
    {"vocab": "Zero", "image": "assets/images/numbers-00.png", "type": "Numbers"},
    {"vocab": "One", "image": "assets/images/numbers-01.png", "type": "Numbers"},
    {"vocab": "Two", "image": "assets/images/numbers-02.png", "type": "Numbers"},
    {"vocab": "Three", "image": "assets/images/numbers-03.png", "type": "Numbers"},
    {"vocab": "Four", "image": "assets/images/numbers-04.png", "type": "Numbers"},
    {"vocab": "Five", "image": "assets/images/numbers-05.png", "type": "Numbers"},
    {"vocab": "Six", "image": "assets/images/numbers-06.png", "type": "Numbers"},
    {"vocab": "Seven", "image": "assets/images/numbers-07.png", "type": "Numbers"},
    {"vocab": "Eight", "image": "assets/images/numbers-08.png", "type": "Numbers"},
    {"vocab": "Nine", "image": "assets/images/numbers-09.png", "type": "Numbers"},
    {"vocab": "Ten", "image": "assets/images/numbers-10.png", "type": "Numbers"},
    {"vocab": "Twenty", "image": "assets/images/numbers-20.png", "type": "Numbers"},
    {"vocab": "Thirty", "image": "assets/images/numbers-30.png", "type": "Numbers"},
    {"vocab": "Forty", "image": "assets/images/numbers-40.png", "type": "Numbers"},
    {"vocab": "Fifty", "image": "assets/images/numbers-50.png", "type": "Numbers"},
    {"vocab": "Sixty", "image": "assets/images/numbers-60.png", "type": "Numbers"},
    {"vocab": "Seventy", "image": "assets/images/numbers-70.png", "type": "Numbers"},
    {"vocab": "Eighty", "image": "assets/images/numbers-80.png", "type": "Numbers"},
    {"vocab": "Ninety", "image": "assets/images/numbers-90.png", "type": "Numbers"},
    {"vocab": "One hundred", "image": "assets/images/numbers-100.png", "type": "Numbers"},
    
    // Descriptors
    {"vocab": "Bigger", "image": "assets/images/descriptors-bigger.png", "type": "Descriptors"},
    {"vocab": "Fewer", "image": "assets/images/descriptors-fewer.png", "type": "Descriptors"},
    {"vocab": "Greater", "image": "assets/images/descriptors-greater.png", "type": "Descriptors"},
    {"vocab": "Heavier", "image": "assets/images/descriptors-heavier.png", "type": "Descriptors"},
    {"vocab": "Height", "image": "assets/images/descriptors-height.png", "type": "Descriptors"},
    {"vocab": "Larger", "image": "assets/images/descriptors-larger.png", "type": "Descriptors"},
    {"vocab": "Length", "image": "assets/images/descriptors-length.png", "type": "Descriptors"},
    {"vocab": "Lighter", "image": "assets/images/descriptors-lighter.png", "type": "Descriptors"},
    {"vocab": "Long", "image": "assets/images/descriptors-long.png", "type": "Descriptors"},
    {"vocab": "Short", "image": "assets/images/descriptors-short.png", "type": "Descriptors"},
    {"vocab": "Smaller", "image": "assets/images/descriptors-smaller.png", "type": "Descriptors"},
    {"vocab": "Tall", "image": "assets/images/descriptors-tall.png", "type": "Descriptors"},
    
    // Comparisons
    {"vocab": "Above. Under", "image": "assets/images/comparisons-01.png", "type": "Comparisons"},
    {"vocab": "Outside. Inside", "image": "assets/images/comparisons-02.png", "type": "Comparisons"},
    {"vocab": "Many. Few", "image": "assets/images/comparisons-03.png", "type": "Comparisons"},
    {"vocab": "Less. More", "image": "assets/images/comparisons-04.png", "type": "Comparisons"},
    {"vocab": "Small. Big", "image": "assets/images/comparisons-05.png", "type": "Comparisons"},
    {"vocab": "Long. Short", "image": "assets/images/comparisons-06.png", "type": "Comparisons"},
    
    // Prepositions
    {"vocab": "Above", "image": "assets/images/prepositions-above.png", "type": "Prepositions"},
    {"vocab": "Behind", "image": "assets/images/prepositions-behind.png", "type": "Prepositions"},
    {"vocab": "Below", "image": "assets/images/prepositions-below.png", "type": "Prepositions"},
    {"vocab": "Beside", "image": "assets/images/prepositions-beside.png", "type": "Prepositions"},
    {"vocab": "Between", "image": "assets/images/prepositions-between.png", "type": "Prepositions"},
    {"vocab": "By", "image": "assets/images/prepositions-by.png", "type": "Prepositions"},
    {"vocab": "In front", "image": "assets/images/prepositions-infront.png", "type": "Prepositions"},
    {"vocab": "Inside", "image": "assets/images/prepositions-inside.png", "type": "Prepositions"},
    {"vocab": "Left", "image": "assets/images/prepositions-left.png", "type": "Prepositions"},
    {"vocab": "Outside", "image": "assets/images/prepositions-outside.png", "type": "Prepositions"},
    {"vocab": "Right", "image": "assets/images/prepositions-right.png", "type": "Prepositions"},
    {"vocab": "Under", "image": "assets/images/prepositions-under.png", "type": "Prepositions"}
  ];

  List<Map<String, String>> get _currentDeck {
    return _allCards.where((card) => card['type'] == _selectedCategory).toList();
  }

  void _initTts() async {
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.3);
    if (_currentDeck.isNotEmpty) {
      _speakWord(_currentDeck[_currentIndex]['vocab']!);
    }
  }

  void _speakWord(String text) async {
    if (!_isEnglish) {
      try {
        var translation = await translator.translate(text, to: 'es');
        await flutterTts.setLanguage("es-ES");
        await flutterTts.speak(translation.text);
      } catch (e) { debugPrint("Error: $e"); }
    } else {
      await flutterTts.setLanguage("en-US");
      await flutterTts.speak(text);
    }
  }

  void showNextCard() {
    setState(() => _currentIndex = (_currentIndex + 1) % _currentDeck.length);
    _speakWord(_currentDeck[_currentIndex]['vocab']!);
  }

  void showPreviousCard() {
    setState(() => _currentIndex = (_currentIndex - 1 + _currentDeck.length) % _currentDeck.length);
    _speakWord(_currentDeck[_currentIndex]['vocab']!);
  }

  void shuffleDeck() {
    setState(() {
      _currentIndex = 0;
      _currentDeck.shuffle(); 
    });
    _speakWord(_currentDeck[_currentIndex]['vocab']!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF85C2FB), 
      body: SafeArea(
        child: Stack(
          children: [
            _selectedCategory == null ? _buildDeckMenu() : _buildFlashcardPlayer(),

            // back button
            Positioned(
              top: 30,
              left: 30,
              child: _navButton("BACK", () {
                if (_selectedCategory == null) {
                  // Case A: On the Deck Choice Menu -> Go back to Homepage
                  Navigator.pushReplacement(
                    context, 
                    MaterialPageRoute(
                      builder: (context) => const homePage(showFlashcards: true),
                    ),
                  );
                } else {
                  // Case B: Inside a Deck -> Go back to the Deck Choice Menu
                  setState(() {
                    _selectedCategory = null;
                  });
                }
              }),
            ),

            // buttons
            Positioned(
              bottom: 30,
              left: 30,
              child: Row(
                children: [
                  _bikiIconButton('assets/images/homeButton.png', () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => homePage()));
                  }),
                  const SizedBox(width: 20),
                  if (_selectedCategory != null) ...[
                    _bikiIconButton('assets/images/speakButton.png', () {
                      _speakWord(_currentDeck[_currentIndex]['vocab']!);
                    }),
                    const SizedBox(width: 20),
                    _bikiIconButton(
                      _isEnglish ? 'assets/images/englishButton.png' : 'assets/images/spanishButton.png',
                      () {
                        setState(() => _isEnglish = !_isEnglish);
                        _speakWord(_currentDeck[_currentIndex]['vocab']!);
                      },
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // deck
  Widget _buildDeckMenu() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Choose a Deck", 
                style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: Wrap(
                spacing: 30, 
                runSpacing: 30, 
                alignment: WrapAlignment.center,
                children: [
                  _categoryButton("Shapes"),
                  _categoryButton("Numbers"),
                  _categoryButton("Descriptors"),
                  _categoryButton("Comparisons"),
                  _categoryButton("Prepositions"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // cards
  Widget _buildFlashcardPlayer() {
    double progress = _currentDeck.isEmpty ? 0 : (_currentIndex + 1) / _currentDeck.length;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 100.0, vertical: 10),
            child: Column(
              children: [
                Text(
                  "Card ${_currentIndex + 1} of ${_currentDeck.length}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white24,
                  color: Colors.greenAccent,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ],
            ),
          ),

          SizedBox(
            width: 450, height: 450,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20), 
                      child: Image.asset(_currentDeck[_currentIndex]['image']!)
                    ),
                  ),
                  const Divider(height: 1, thickness: 2),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 25), 
                    child: Text(
                      _currentDeck[_currentIndex]['vocab']!, 
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold), 
                      textAlign: TextAlign.center
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _navButton("PREV", showPreviousCard),
              const SizedBox(width: 15),
              _navButton("NEXT", showNextCard),
              const SizedBox(width: 15),
              ElevatedButton(
                onPressed: shuffleDeck,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFEDB2), 
                  minimumSize: const Size(60, 60), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                ),
                child: const Icon(Icons.shuffle, color: Colors.black),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // helpers
  Widget _categoryButton(String category) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
          _currentIndex = 0;
        });
        _initTts();
      },
      child: Container(
        width: 220, height: 220,
        decoration: BoxDecoration(
          color: const Color(0xFFFFEDB2),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Center(
          child: Text(category, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _navButton(String label, VoidCallback onPressed) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFFFEDB2),
      foregroundColor: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      textStyle: const TextStyle(
        fontSize: 20, 
        fontWeight: FontWeight.bold,
        fontFamily: 'Bukukoo',
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
    ),
    child: Text(label),
  );
}

  Widget _bikiIconButton(String assetPath, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Image.asset(assetPath, width: 90, height: 90));
  }
}