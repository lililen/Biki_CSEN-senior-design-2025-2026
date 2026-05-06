import 'package:flutter/material.dart';

class buttons extends StatelessWidget{
  final VoidCallback onHome;
  final VoidCallback onSpeak;
  final VoidCallback onToggleLanguage;
  final VoidCallback onSubmit;
  final bool isSpanish;

  final double? progress;

  const buttons({
    super.key,
    required this.onHome,
    required this.onSpeak,
    required this.onToggleLanguage,
    required this.onSubmit,
    required this.isSpanish,
    this.progress,
  });

  @override
  Widget build(BuildContext context){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onHome,
                child: Image.asset(
                  'assets/images/homeBUtton.png',
                  width: 80,
                  height: 80,
                ),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: onSpeak,
                child: Image.asset(
                  'assets/images/speakButton.png',
                  width: 80,
                  height: 80,
                ),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: onToggleLanguage,
                child: Image.asset(
                  isSpanish
                    ? 'assets/images/spanishButton.png'
                    : 'assets/images/englishButton.png',
                  width: 80,
                  height: 80,
                ),
              ),
            ],
          ),
          /*
              if (progress != null)
                //const SizedBox(width: 20),
                //Center(
                  SizedBox(
                    width: 300,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 15,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  ),
                //),*/
          ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB6F189),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(
                fontSize: 25,
                color: Colors.black,
                fontFamily: 'Bukukoo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}