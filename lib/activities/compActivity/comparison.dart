import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_app/backend/authService.dart';
import 'dart:math';
import 'comp_qlist.dart';
import 'comp_qclass.dart';
import '../../pages/HomePage.dart';
import '../../buttons/buttons.dart';
import '../../buttons/progressBar.dart';
import '../../backend/hiveService.dart';

//import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:js' as js;
//import 'package:flutter/material.dart';

class Comparison extends StatefulWidget{
  @override
  _ComparisonState createState() => _ComparisonState();
}

class _ComparisonState extends State<Comparison>{
  late String userId;
  late List<Question> shuffledQs;
  int currentQIndex = 0;
  late Question currentQ;
  String? leftDropped;
  String? rightDropped;
  bool isSpanish = false;
  bool _isGreen = false;
  bool _isRed = false;
  bool _gameCompleted = false;
  int score = 0;
  int numQs = 8;
  //final FlutterTts flutterTts = FlutterTts();

  @override
  void initState(){
    super.initState();
    shuffledQs = List<Question>.from(questions)..shuffle();
    currentQ = shuffledQs[0];
    currentQIndex = 0;
  }

  void speakQ() async{
    //String tts = "";
    if (isSpanish){
      //tts = currentQ.spanishQ;
      //flutterTts.setLanguage("es-ES");
      //flutterTts.setVoice({"name": "Monica", "locale": "es-ES"});
      List<String> partsS = [];

      if (leftDropped == currentQ.leftAnswer){
        partsS.add(currentQ.leftSpanish);
      }
      else if (leftDropped == currentQ.rightAnswer){
        partsS.add(currentQ.rightSpanish);
      }

      partsS.add(currentQ.spanishQ);

      if (rightDropped == currentQ.leftAnswer){
        partsS.add(currentQ.leftSpanish);
      }
      else if(rightDropped == currentQ.rightAnswer){
        partsS.add(currentQ.rightSpanish);
      }

      String fullPhrase = partsS.join(' ');
      js.context.callMethod(
        'eval', 
        ["""
          var utterance = new SpeechSynthesisUtterance("$fullPhrase");
          utterance.lang = "es-ES";
          speechSynthesis.speak(utterance);
        """]
      );
     // await flutterTts.speak(fullPhrase);
    }

    else{
      //tts = currentQ.englishQ;
      //flutterTts.setLanguage("en-US");
      //flutterTts.setVoice({"name": "Samantha", "locale": "en-US"});
      List<String> partsE = [];

      if(leftDropped == currentQ.leftAnswer){
        partsE.add(currentQ.leftEnglish);
      }
      else if(leftDropped == currentQ.rightAnswer){
        partsE.add(currentQ.rightEnglish);
      }

      partsE.add(currentQ.englishQ);

      if(rightDropped == currentQ.leftAnswer){
        partsE.add(currentQ.leftEnglish);
      }
      else if(rightDropped == currentQ.rightAnswer){
        partsE.add(currentQ.rightEnglish);
      }

      String fullPhrase = partsE.join(' ');
      js.context.callMethod(
        'eval', 
        ["""
          var utterance = new SpeechSynthesisUtterance("$fullPhrase");
          utterance.lang = "en-US";
          speechSynthesis.speak(utterance);
        """]
      );
     // await flutterTts.speak(fullPhrase);
    }
  }

  void toggleLanguage(){
    setState((){
      isSpanish = !isSpanish;
    });
  }

  bool get isAnswerCorrect {
    return leftDropped == currentQ.leftAnswer &&
           rightDropped == currentQ.rightAnswer;
  }
/*
  void nextQuestion(){
    setState((){
      if (currentQIndex + 1 >= shuffledQs.length){
        _gameCompleted = true;

        final box = await Hive.openBox('scores');
        await box.add({
          'userId': userId,
          'score': score,
          'activityType': 'comparison',
        });

        Future.delayed(Duration(seconds: 3), (){
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => homePage()),
          );
        });
        return;
      }
      currentQIndex++;
      currentQ = shuffledQs[currentQIndex];
      leftDropped = null;
      rightDropped = null;
    });
  }
*/
/*
Future<void> nextQuestion() async {
  setState(() {
    if (currentQIndex + 1 >= shuffledQs.length){
      _gameCompleted = true;
      return;
    }
    currentQIndex++;
    currentQ = shuffledQs[currentQIndex];
    leftDropped = null;
    rightDropped = null;
  });

  if (currentQIndex + 1 >= shuffledQs.length){
    final box = await Hive.openBox('scores');
    await box.add({
      'userId': AuthService.currentUserId,
      'score': score,
      'activityType': 'comparison',
    });

    await Future.delayed(Duration(seconds: 3));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => homePage()),
      );
    }
  }
}*/

  Future<void> nextQuestion() async {
    bool isLastQ = (currentQIndex + 1 >= shuffledQs.length);

    if (isLastQ) {
      double scoreFraction = score / shuffledQs.length;

      await HiveService.addScore(
        AuthService.currentUserId,
        'comparison',
        scoreFraction,
      );

      setState(() {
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
        currentQ = shuffledQs[currentQIndex];
        leftDropped = null;
        rightDropped = null;
      });
    }
  }

  void checkAnswer(){
    print("checkAnswer called - gameCompleted: $_gameCompleted");//TEST
    print("leftDropped: $leftDropped, rightDropped: $rightDropped");//TEST
    if (_gameCompleted){
      print("Game already completed, returning");//TEST
      return;
    }

    if (leftDropped != null && rightDropped != null){
      if (isAnswerCorrect){
        score++;
        setState((){
          _isGreen = true;
        });

        Future.delayed(Duration(milliseconds: 600), (){
          print("RIGHT- 600ms delay - calling nextQuestion");//TEST
          setState((){
            _isGreen = false;
          });
          nextQuestion();
        });
      }
      else{
        setState((){
          _isRed = true;
        });
        Future.delayed(Duration(milliseconds: 600), (){
          print("WRONG- 600ms delay - calling nextQuestion");//TEST
          setState((){
            _isRed = false;
          });
          nextQuestion();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      home: Scaffold(
        body: Container(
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (currentQ.contextImage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Image.asset(
                          currentQ.contextImage!,
                          width: 200,
                          height: 200,
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: currentQ.draggableImages.map((imgPath){
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Draggable<String>(
                            data: imgPath,
                            child: Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.2),
                              ),
                              child: Center(
                                child: SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Image.asset(
                                    imgPath,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            feedback: Material(
                              color: Colors.transparent,
                              child: Center(
                                child: Image.asset(
                                  imgPath,
                                  width: 150,
                                  height: 150,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            childWhenDragging: Container(
                              color: Colors.transparent,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 5),
              
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DragTarget<String>(
                          onAcceptWithDetails: (details){
                            setState((){
                              final newDropped = details.data;
                              if (rightDropped == newDropped){
                                rightDropped = null;
                              }
                              leftDropped = newDropped;
                            });
                            speakQ();
                          },
                          builder: (context, candidateData, rejectedData){
                            Color targetColor;
                              if (_isGreen)
                                  targetColor = Colors.green;
                                else if (_isRed)
                                  targetColor = Colors.red;
                                else 
                                  targetColor = Colors.white.withOpacity(0.2);
                            return Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: targetColor,
                                //border: Border.all(color: Colors.grey),
                              ),
                              child: leftDropped != null
                                ? Draggable<String>(
                                  data: leftDropped!,
                                  feedback: Image.asset(leftDropped!, width: 100, height: 100),
                                  childWhenDragging: Container(),
                                  onDragCompleted: () {
                                    setState((){
                                      leftDropped = null;
                                    });
                                  },
                                  child: Center(
                                    child: SizedBox(
                                      width: 120,
                                      height: 120,
                                      child: Image.asset(
                                        leftDropped!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                )
                                : null,
                            );
                          },
                        ),
                        SizedBox(width: 20),
                        Image.asset(
                          currentQ.question,
                          width: 400,
                          height: 200,
                        ),
                        SizedBox(width: 20),
                        DragTarget<String>(
                          onAcceptWithDetails: (details) {
                            setState((){
                              final newDropped = details.data;
                              if (leftDropped == newDropped){
                                leftDropped = null;
                              }
                              rightDropped = newDropped;
                            });
                            speakQ();
                          },
                          builder: (context, candidateData, rejectedData){
                            Color targetColor;
                              if (_isGreen)
                                  targetColor = Colors.green;
                                else if (_isRed)
                                  targetColor = Colors.red;
                                else 
                                  targetColor = Colors.white.withOpacity(0.2);
                            return Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:  targetColor,
                              ),
                              child: rightDropped != null
                                ? Draggable<String>(
                                  data: rightDropped!,
                                  feedback: Image.asset(rightDropped!, width: 100, height: 100),
                                  childWhenDragging: Container(),
                                  onDragCompleted: (){
                                    setState((){
                                      rightDropped = null;
                                    });
                                  },
                                  child: Center(
                                    child: SizedBox(
                                      width: 120,
                                      height: 120,
                                      child: Image.asset(
                                        rightDropped!,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                )
                                : null,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),

              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: buttons(
                  onHome: (){
                    Navigator.pushReplacement(
                      context, 
                      MaterialPageRoute(builder: (context) => homePage()),
                    );
                  },
                  onSpeak: speakQ,
                  onToggleLanguage: toggleLanguage,
                  onSubmit: checkAnswer,
                  isSpanish: isSpanish,
                  progress: score / numQs,
                ),
              ),
              if (_gameCompleted)
                //return MaterialApp(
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
                              'Score: $score / ${shuffledQs.length}',
                              style: TextStyle(fontSize: 24, color: Colors.black),
                            )
                          ],
                        ),
                      ),
                    ),
                //);
            ],
          ),
        ),
      ),
    );
  }
}