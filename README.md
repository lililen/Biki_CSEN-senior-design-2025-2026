# Biki — Early Math Learning App

Biki is a Flutter-based educational app built as a senior design project (2025–2026) at CSEN. It helps early learners (kindergarten level) practice math vocabulary, spatial concepts, and arithmetic through interactive flashcards and handwriting activities.


## Google Drive Files:

https://drive.google.com/drive/folders/1ko7Et0QJHD2HacPrWP97nLsgNQ73GQ6y?usp=sharing

---

## Features

### Role Selection
The start screen lets users identify as a **Teacher**, **Student (Classroom)**, or **Student (Independent)** before entering the app.

| Role | Login Type |
|------|-----------|
| Teacher | Username + password |
| Student (Classroom) | Username + class code |
| Student (Independent) | Username only — account auto-created locally |

Independent student accounts are stored on-device using `shared_preferences`.

### Activities

#### Flashcard Activity (`Flashcards`)
Visual flashcard deck covering spatial and comparison vocabulary:
- Words: Above/Under, Outside/Inside, Many/Few, Less/More, Small/Big, Long/Short
- Each card shows an image paired with the vocabulary text
- Navigation: PREV / NEXT / Shuffle
- **Text-to-speech** reads each card aloud in English or Spanish (toggle with the translate button)
- Progress bar tracks position in the deck

#### Flashcard Game (`FlashcardPage`) — Web only
Speech-recognition vocabulary game backed by the Web Speech API:
- Pre-loaded with ~80 kindergarten math terms (e.g., *addend*, *greater than*, *hexagon*)
- Student says the word aloud; the app listens and checks for a match
- 3 tries per word; words not mastered are recycled back into the queue
- "Hear Word" button reads the target word aloud

#### Math Handwriting Activity (`MathHandwritingPage`)
10-round addition and subtraction practice (operands 0–10, results 0–20):

1. **Expression phase** — student draws the full expression (e.g., `3 + 5 = ?`) on a canvas; a spread-detection algorithm validates the drawing covers the expected width
2. **Answer phase** — student taps their answer in a 0–20 number grid, then draws that number on the canvas to confirm
3. **Copy mode** — after 3 failed attempts the answer is revealed and the student copies it
4. Progress badge and visual try-dots (red = used) guide the student through each round

---

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── pages/
│   ├── StartPage.dart               # Role selection home screen
│   ├── TeacherLogin.dart            # Teacher login form
│   ├── ClassLogin.dart              # Classroom student login
│   └── IndependentLogin.dart        # Independent student login
└── activities/
    ├── flashcards.dart              # Visual flashcard deck (TTS + translate)
    ├── flashcard_page.dart          # Speech-recognition vocab game (web)
    ├── math_handwriting_page.dart   # Math handwriting & answer activity
    └── drag-game2/                  # Drag-and-drop game (in progress)
        ├── game2.dart
        ├── question_class.dart
        ├── question_widget.dart
        └── questions_list.dart

assets/
├── images/                          # Mascot, vocab images, comparison cards
└── components/                      # UI icons (repeat, translate)
```

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_tts` | Text-to-speech for flashcard audio |
| `translator` | Google Translate (English ↔ Spanish) |
| `shared_preferences` | On-device storage for independent user accounts |
| `cupertino_icons` | iOS-style icon set |

---

## Getting Started

**Prerequisites:** Flutter SDK ≥ 3.10.4

```bash
# Install dependencies
flutter pub get

# Run on a connected device or simulator
flutter run

# Run on web (required for the speech-recognition Flashcard Game)
flutter run -d chrome
```

> The `FlashcardPage` speech-recognition feature relies on the Web Speech API and only works when running in a browser (`flutter run -d chrome`).

---

## Platforms

The app targets Android, iOS, macOS, Linux, Windows, and Web. The speech-recognition flashcard game is web-only due to its dependency on `dart:js` and the browser's Web Speech API.
