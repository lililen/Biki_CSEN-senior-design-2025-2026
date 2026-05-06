import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'progressCircle.dart';
import 'package:flutter_app/backend/authService.dart';
import 'package:flutter_app/backend/hiveService.dart';
import 'HomePage.dart';

class ProgressPage extends StatefulWidget{
  @override
  _ProgressPageState createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage>{
  String username = "";
  bool isLoading = true;
  double comparisonProgress = 0.0;
  double wordDragProgress = 0.0;
  double writeMathProgress = 0.0;

  @override
  void initState(){
    super.initState();
    loadUserAndProgress();
  }

  Future<void> loadUserAndProgress() async{
    setState((){
      //username = AuthService.currentUserId;
      isLoading = false;
    });

    await AuthService.loadCurrentUser();

    final userProgress = await HiveService.getUserProgress(AuthService.currentUserId);

    if (userProgress != null){
      double avgComp = userProgress.avg('comparison');
      double avgWordDrag = userProgress.avg('Word Drag');
      //double avgWriteMath = userProgress.avg('Write Math');
      setState((){
        username = AuthService.currentUserId;
        comparisonProgress = avgComp;
        wordDragProgress = avgWordDrag;
        //writeMathProgress = avgWriteMath;
        isLoading = false;
      });
    }
    else{
      setState((){
        username = AuthService.currentUserId;
        comparisonProgress = 0.0;
        wordDragProgress = 0.0;
        writeMathProgress = 0.0;
        isLoading = false;
      });
    }
  }

  @override 
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: const Color(0xFF85C2FB),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 20, bottom: 50),
                child: Center(
                  child: Text(
                    "$username's progress",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(20),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ProgressCircle(
                      progress: comparisonProgress, 
                      activityName: "Comparison"
                    ),
                    ProgressCircle(
                      progress: wordDragProgress,
                      activityName: "Word Drag"
                    ),
                    ProgressCircle(
                      progress: 0.0,
                      activityName: "Write Math"
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: GestureDetector(
              onTap: (){
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => homePage(),
                  ),
                );
              },
              child: Image.asset(
                'assets/images/homeButton.png',
                width: 80,
                height: 80,
              ),
            ),
          ),
        ],
      ),
    );
  }
}