import 'package:flutter/material.dart';
import 'TeacherLogin.dart';
import 'ClassLogin.dart';
import 'IndependentLogin.dart';
import '../activities/flashcard_page.dart';

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  _StartPageState createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF), // just a solid color
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/biki.png',
              width: 180, 
            ),
            const SizedBox(height: 20),
            Text(
              'Are you a...',
              style: TextStyle(
                fontSize: 24,
                color: const Color(0xFF8D6EA5),
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TeacherLogin()),
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFFFEDB2),
                side: const BorderSide(color: Colors.black),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'Teacher',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 20),

            PopupMenuButton<String>(
              onSelected: (value){
                if(value == 'classroom'){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ClassLogin()),
                  );
                }
                else if (value == 'independent'){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => IndependentLogin()),
                  );
                }
              },
            
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                PopupMenuItem(
                  value: 'classroom',
                  child: Text('Classroom'),
                ),
                PopupMenuItem(
                  value: 'independent',
                  child: Text('Independent'),
                ),
              ],

              child: OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFEDB2),
                  side: const BorderSide(color: Colors.black),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'Student',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
 const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FlashcardPage()),
                );
              },
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFFFEDB2),
                side: const BorderSide(color: Colors.black),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'Flashcards',
                'Play Flashcards',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
        