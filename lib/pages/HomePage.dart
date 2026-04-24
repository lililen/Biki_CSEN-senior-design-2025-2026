import 'package:flutter/material.dart';
import '../activities/compActivity/comparison.dart';
import '../activities/fc/flashcards.dart'; 
import '../activities/fc/fpractice.dart';

class homePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<homePage> {
  bool _showFlashcardMenu = false;

  @override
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
      children: [
        _largeSquareButton('Drag and Drop', () {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Comparison()));
        }),
        const Spacer(),
        _largeSquareButton('Listen', () {}),
        const Spacer(),
        _largeSquareButton('Speak', () {}),
      ],
    );
  }

  Widget _buildFlashcardMenu() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _largeSquareButton('Learn', () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const Flashcards()));
        }),
        const SizedBox(width: 80),
        _largeSquareButton('Practice', () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const PracticePage()));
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