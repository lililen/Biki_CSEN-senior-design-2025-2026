import 'package:flutter/material.dart';
import '../activities/compActivity/comparison.dart';
import '../activities/fc/flashcards.dart'; 
import '../activities/fc/fpractice.dart';
import '../activities/math_handwriting_page.dart';
import '../activities/drag-game2/game2.dart';
import 'progress.dart';

class homePage extends StatefulWidget {
  final bool showFlashcards;
  const homePage({super.key, this.showFlashcards = false});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<homePage> {
  late bool _showFlashcardMenu;

  @override
  void initState() {
    super.initState();
    _showFlashcardMenu = widget.showFlashcards; 
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8D6EA5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Image.asset('images/biki.png', height: 150),
        toolbarHeight: 200,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Padding(
          padding: const EdgeInsets.only(top: 30, bottom: 30),
          child: Stack(
            children: [
              // Left side: Language buttons
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Image.asset('images/speakButton.png', height: 70),
                      const SizedBox(width: 20),
                      Image.asset('images/englishButton.png', height: 70),
                    ],
                  ),
                ),
              ),
              // Right side: Toggle buttons
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _showFlashcardMenu = false),
                        child: Text('Activities',
                            style: TextStyle(
                                color: !_showFlashcardMenu ? const Color(0xFFFFEDB2) : Colors.white,
                                fontSize: 20)),
                      ),
                      const Text(' | ', style: TextStyle(color: Colors.white, fontSize: 20)),
                      TextButton(
                        onPressed: () => setState(() => _showFlashcardMenu = true),
                        child: Text('Flashcards',
                            style: TextStyle(
                                color: _showFlashcardMenu ? const Color(0xFFFFEDB2) : Colors.white,
                                fontSize: 20)),
                      ),
                      const Text(' | ', style: TextStyle(color: Colors.white, fontSize: 20)),
                      TextButton(
                        onPressed: (){
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProgressPage(),
                            ),
                          );
                        },
                        child: const Text('Progress', style: TextStyle(color:Colors.white, fontSize: 20)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 20),
            child: _showFlashcardMenu ? _buildFlashcardMenu() : _buildActivityMenu(),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityMenu() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _largeSquareButton('Comparison', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Comparison()));
        }),
        const SizedBox(width: 80),
        _largeSquareButton('Write Math', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MathHandwritingPage()));
        }),
        const SizedBox(width: 80),
        _largeSquareButton('Word Drag', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DragGame2()));
        }),
      ],
    );
  }

  Widget _buildFlashcardMenu() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _largeSquareButton('Learn', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const Flashcards()));
        }),
        const SizedBox(width: 80),
        _largeSquareButton('Practice', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const FlashcardPage()));
        }),
      ],
    );
  }

  Widget _largeSquareButton(String label, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFFFFEDB2),
        minimumSize: const Size(250, 250),
        side: const BorderSide(color: Colors.black, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
    );
  }
}