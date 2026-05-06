//import 'dart:io';

import 'package:flutter/material.dart';
import 'question_class.dart';
import 'questions_list.dart';
import 'question_widget.dart';
import 'dart:math';
import 'dart:js' as js;
import '../../pages/HomePage.dart';
import '../../buttons/buttons.dart';
import '../../backend/hiveService.dart';
import '../../backend/authService.dart';
import '../../buttons/progressBar.dart';

//const String url = 'https://api.ttsmp3.com/v1/';

//FlutterTts flutterTts = FlutterTts();
enum TtsState { playing, stopped }

class DragGame2 extends StatefulWidget {
  @override
  _DragGame2State createState() => _DragGame2State();
}

class _DragGame2State extends State<DragGame2> {
  late List<Question> shuffledQs;
  late Question currentQuestion;
  TtsState ttsState = TtsState.stopped;
  //String? draggedAnswer; // Variable to store the dragged answer
  bool isSpanish = false;
  bool _gameCompleted = false;
  Color? targetColor;
  int currentQIndex = 0;
  int score = 0;
  late int numQs = shuffledQs.length;
  List<AnswerOption> answerOptions = [];
  AnswerOption? draggedAnswer;

/*
  @override
  void initState() {
    super.initState();
    _pickRandomQuestion();
    //flutterTts.setLanguage("en-US");
  }*/

  @override
  void initState(){
    super.initState();
    shuffledQs = List<Question>.from(questions)..shuffle();
    currentQuestion = shuffledQs[0];
    currentQIndex = 0;

    buildAnswerOptions();
  }

  Future<void> nextQuestion() async{
    bool isLastQ = (currentQIndex + 1 >= shuffledQs.length);

    if (isLastQ){
      double scoreFraction = score / shuffledQs.length;

      await HiveService.addScore(
        AuthService.currentUserId,
        'Word Drag',
        scoreFraction,
      );

      setState((){
        _gameCompleted = true;
      });

      await Future.delayed(Duration(seconds: 3));

      if (mounted){
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => homePage()),
        );
      }
    }
    else{
      setState((){
        currentQIndex++;
        currentQuestion = shuffledQs[currentQIndex];
        draggedAnswer = null;
        targetColor = null;
        buildAnswerOptions();
      });
    }
  }

  void buildAnswerOptions(){
    answerOptions = [
      AnswerOption(currentQuestion.answer, currentQuestion.answerSpanish),
      AnswerOption(currentQuestion.wrong_ans, currentQuestion.wrongSpanish),
    ]..shuffle();
  }
  /*
  void _pickRandomQuestion() {
    setState(() {
      currentQuestion = questions[Random().nextInt(questions.length)];
      draggedAnswer = null; // Reset the dragged answer for the new question
      targetColor = null;

      answerOptions = [
        AnswerOption(currentQuestion.answer, currentQuestion.answerSpanish),
        AnswerOption(currentQuestion.wrong_ans, currentQuestion.wrongSpanish),
      ]..shuffle();
    });
  }*/

  void toggleLanguage(){
    setState((){
      isSpanish = !isSpanish;
    });
  }

  void speakQ() {
    if (isSpanish){
      List<String> partsS = [];
      partsS.add(currentQuestion.qSpanish_pt1);

      if(draggedAnswer != null){
        partsS.add(draggedAnswer!.spanish);
      }
      else {
        partsS.add("...");
      }

      partsS.add(currentQuestion.qSpanish_pt2);

      String fullPhrase = partsS.join(' ');

      var safeText = fullPhrase.replaceAll('"', '\\"');

      js.context.callMethod(
        'eval',
        ["""
          speechSynthesis.cancel();
          var utterance = new SpeechSynthesisUtterance("$safeText");
          utterance.lang = "es-ES";
          speechSynthesis.speak(utterance);
        """]
      );
    }
    else{
      List<String> partsE = [];
      partsE.add(currentQuestion.question_pt1);

      if(draggedAnswer != null){
        partsE.add(draggedAnswer!.english);
      }
      else {
        partsE.add("...");
      }

      partsE.add(currentQuestion.question_pt2);

      String fullPhrase = partsE.join(' ');

      var safeText = fullPhrase.replaceAll('"', '\\"');

      js.context.callMethod(
        'eval',
        ["""
          speechSynthesis.cancel();
          var utterance = new SpeechSynthesisUtterance("$safeText");
          utterance.lang = "en-US";
          speechSynthesis.speak(utterance);
        """]
      );
    }
  }

  void checkAnswer(){
    if (_gameCompleted)
      return;

    if (draggedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please drag an answer before submitting!"),
        ),
      );
      return;
    }

    bool isCorrect = draggedAnswer!.english == currentQuestion.answer;
    setState(() {
      targetColor = isCorrect ? Colors.green : Colors.red;
    });

    if (isCorrect){
      Future.delayed(Duration(seconds: 1), (){
        score++;
        setState((){
          targetColor = null;
        });
        nextQuestion();
      });
    }
    else{
      Future.delayed(Duration(seconds: 1), (){
        setState((){
          targetColor = null;
        });
        nextQuestion();
      });
    }
  }

  Future _speak(String text) async {
    js.context.callMethod('eval', [
      'speechSynthesis.cancel();'
    ]);
    setState(() => ttsState = TtsState.playing);
    js.context.callMethod('eval', [
      """
      var utterance = new SpeechSynthesisUtterance("$text");
      utterance.lang = "en-US";

      utterance.onend = function() {
        console.log("Speech finished");
      };

      speechSynthesis.speak(utterance);
      """
    ]);
    await Future.delayed(Duration(milliseconds: 1500));
    setState(() => ttsState = TtsState.stopped);
    //var result = await flutterTts.speak(text);
    //if (result == 1) setState(() => ttsState = TtsState.playing);
  }

  @override
  Widget build(BuildContext context) {
    return //MaterialApp(
      Scaffold(
      //home: Scaffold(
      //appBar: AppBar(title: Text("Drag Game 2")),
        body: SafeArea(
          child: Container(
            color: const Color(0xFF85C2FB),
          
            child: Stack(
              children: [
                Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ProgressBar(
                  current: currentQIndex + 1,
                  total: shuffledQs.length,
                ),
              ),
                Center(
                //child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 60),
                        child: Center(
                          child: Image.asset(
                            currentQuestion.main_img,
                            width: 300,
                            height: 300,
                          ),
                        ),
                      ),
                      SizedBox(height: 50),

                      // DRAGGABLE ANSWER OPTIONS
                      Row(
                        //mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: answerOptions.map((ans){
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Draggable<AnswerOption>(
                              data: ans,
                              feedback: Material(
                                child: Text(
                                  ans.english,
                                  style: TextStyle(fontSize: 25, color: Colors.blue),
                                ),
                              ),
                              child: Text(
                                ans.english,
                                style: TextStyle(fontSize: 25),
                              ),
                            ),
                          );
                        }).toList(),
                        /*
                        children: [
                          Draggable<String>(
                            data: currentQuestion.wrong_ans,
                            feedback: Material(
                              child: Text(currentQuestion.wrong_ans, style: TextStyle(fontSize: 25, color: Colors.blue)),
                            ),
                            child: Text(currentQuestion.wrong_ans, style: TextStyle(fontSize: 25)),
                          ),
                          SizedBox(width: 20),
                          Draggable<String>(
                            data: currentQuestion.answer,
                            feedback: Material(
                              child: Text(currentQuestion.answer, style: TextStyle(fontSize: 25, color: Colors.blue)),
                            ),
                            child: Text(currentQuestion.answer, style: TextStyle(fontSize: 25)),
                          ),
                        ],*/
                      ),

                      SizedBox(height: 50),

                      // DRAG TARGET
                      Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              currentQuestion.question_pt1,
                              style: TextStyle(
                                fontSize: 25,
                              )
                            ),
                            DragTarget<AnswerOption>(
                              builder: (context, candidateData, rejectedData) {
                                return Container(
                                  height: 80,
                                  width: 200,
                                  color: targetColor ?? Colors.blue[100],
                                  child: Center(
                                    child: Text(
                                      draggedAnswer != null
                                        ? (isSpanish ? draggedAnswer!.spanish : draggedAnswer!.english)
                                        : "Drop Answer Here",
                                      style: TextStyle(
                                        color: draggedAnswer != null ? Colors.black : Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onAccept: (receivedAnswer) {
                                setState(() {
                                  draggedAnswer = receivedAnswer; // Store the dragged answer
                                });
                                print(receivedAnswer);
                                speakQ();
                              },
                            ),
                            Text(
                              currentQuestion.question_pt2,
                              style: TextStyle(
                                fontSize: 25,
                              )
                            ),
                          ],
                      ),

                      SizedBox(height: 50),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: buttons(
                        onHome: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => homePage()),
                          );
                        },
                        onSpeak: speakQ,
                        onToggleLanguage: toggleLanguage,
                        onSubmit: checkAnswer,
                        isSpanish: isSpanish,
                      ),
                ),
                      //const SizedBox(height: 10),

                      if (_gameCompleted)
                        Container(
                            color: Colors.white.withOpacity(0.7),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Game Over!',
                                    style: TextStyle(fontSize: 24, color: Colors.black),
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    'Score: $score / $numQs',
                                    style: TextStyle(fontSize: 24, color: Colors.black),
                                  )
                                ],
                              ),
                            ),
                          ),
                        
                ],
              ),
          ),
        ),
    );
  }
}