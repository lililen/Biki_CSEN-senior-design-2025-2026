import 'package:flutter/material.dart';
import 'TeacherLogin.dart';
import 'ClassLogin.dart';
import 'IndependentLogin.dart';
import '../activities/flashcard_page.dart';
import '../activities/flashcards.dart'; // The last import
import '../activities/math_handwriting_page.dart'; // The last import

class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  _StartPageState createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Logo
              Image.asset(
                'assets/images/biki.png',
                width: 180,
                // Fallback icon if the image fails to load
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.school, size: 80, color: Color(0xFF8D6EA5)),
              ),
              
              const SizedBox(height: 20),
              
              const Text(
                'Are you a...',
                style: TextStyle(
                  fontSize: 24,
                  color: Color(0xFF8D6EA5),
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // 2. Teacher
              _buildMenuButton(
                context,
                label: 'Teacher',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TeacherLogin()),
                  );
                },
              ),

              const SizedBox(height: 20),

              // 3. Student Popup Menu
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'classroom') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ClassLogin()),
                    );
                  } else if (value == 'independent') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const IndependentLogin()),
                    );
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem(value: 'classroom', child: Text('Classroom')),
                  const PopupMenuItem(value: 'independent', child: Text('Independent')),
                ],
                // We wrap the button in AbsorbPointer so the PopupMenu handles the tap
                child: AbsorbPointer(
                  child: _buildMenuButton(
                    context,
                    label: 'Student',
                    onPressed: () {}, 
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 4. Flashcard Page
              _buildMenuButton(
                context,
                label: 'Play Flashcards',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FlashcardPage()),
                  );
                },
              ),

              const SizedBox(height: 20),

              // 5. Flashcards Activity Button
              _buildMenuButton(
                context,
                label: 'Flashcard Activity',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const Flashcards()),
                  );
                },
              ),
              // 6. Math Writing Button
              _buildMenuButton(
                context,
                label: 'Math Activity',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MathHandwritingPage()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to ensure all buttons in Biki look consistent
  Widget _buildMenuButton(BuildContext context, {required String label, required VoidCallback onPressed}) {
    return OutlinedButton(
      onPressed: onPressed,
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
        minimumSize: const Size(220, 60), // Keeps buttons the same size
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 20,
          color: Colors.black,
        ),
      ),
    );
  }
}