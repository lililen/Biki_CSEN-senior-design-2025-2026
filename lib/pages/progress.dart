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

  @override
  void initState(){
    super.initState();
    loadUserAndProgress();
  }

  Future<void> loadUserAndProgress() async{
    //final prefs = await SharedPreferences.getInstance();
    //await AuthService.loadCurrentUser();
    setState((){
      //username = AuthService.currentUserId;
      isLoading = false;
    });

    await AuthService.loadCurrentUser();

    final userProgress = await HiveService.getUserProgress(AuthService.currentUserId);

    if (userProgress != null){
      double avgComp = userProgress.avg('comparison');
      double avgWordDrag = userProgress.avg('Word Drag');
      setState((){
        username = AuthService.currentUserId;
        comparisonProgress = avgComp;
        wordDragProgress = avgWordDrag;
        isLoading = false;
      });
    }
    else{
      setState((){
        username = AuthService.currentUserId;
        comparisonProgress = 0.0;
        wordDragProgress = 0.0;
        isLoading = false;
      });
    }
  }

  @override 
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: (){
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => homePage(),
                    ),
                  );
                },
                child: Text(
                  'Activities',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20
                  ),
                ),
              ),
              const Text(
                '|',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20
                ),
              ),
              TextButton(
                onPressed: null,
                child: Text(
                  'Flashcards',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20
                  ),
                ),
              ),
              const Text(
                '|',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20
                ),
              ),
              TextButton(
                onPressed: null,
                child: Text(
                  'Progress',
                  style: TextStyle(
                    color: Color(0xFFFFEDB2),
                    fontSize: 20
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      backgroundColor: const Color(0xFF85C2FB),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 50, bottom: 20),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}