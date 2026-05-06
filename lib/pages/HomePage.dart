import 'package:flutter/material.dart';
import '../activities/compActivity/comparison.dart';
import '../activities/drag-game2/game2.dart';
import 'progress.dart';

class homePage extends StatefulWidget { 
  @override _HomePageState createState() => _HomePageState(); 
  } 
  class _HomePageState extends State<homePage> { 
    @override 
    Widget build(BuildContext context){ 
      return Scaffold( appBar: AppBar( 
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Image.asset( 
          'images/biki.png', 
          height: 150, 
        ),
        toolbarHeight: 200, 
        backgroundColor: Colors.transparent, 
        elevation: 0, 
        flexibleSpace: Padding( 
          padding: const EdgeInsets.only(top: 30, bottom: 30), 
          child: SizedBox.expand( 
            child: Stack( 
              alignment: Alignment.center, 
              children: [ 
                Align( 
                  alignment: Alignment.centerLeft, 
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal:20),
                    child: Row( 
                      //mainAxisSize: MainAxisSize.min, 
                      children:[ 
                        Image.asset( 
                          'images/speakButton.png', 
                          height: 70, 
                        ), 
                        const SizedBox(width: 20), 
                        Image.asset( 
                          'images/englishButton.png', 
                          height: 70, 
                        ), 
                      ], 
                    ), 
                  ),
                ), /*
                centerTitle: true,
                title: Image.asset( 
                  'images/biki.png', 
                  height: 150, 
                ),*/
                Align( 
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20), 
                    child: Row( 
                      mainAxisSize: MainAxisSize.min, 
                      children: [ 
                        TextButton( 
                          onPressed: () {}, 
                          child: const Text( 
                            'Activities', 
                            style: TextStyle(
                              color: Color(0xFFFFEDB2), 
                              fontSize: 20
                            ), 
                          ), 
                        ), 
                        const Text( 
                          ' | ', 
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: 20
                          ), 
                        ), 
                        TextButton( 
                          onPressed: () {}, 
                          child: const Text( 
                            'Flashcards', 
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 20
                            ), 
                          ), 
                        ),
                        const Text( 
                          ' | ', 
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: 20
                          ), 
                        ), 
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                            context, 
                            MaterialPageRoute(
                              builder: (context) => ProgressPage(),
                            ),
                          );

                          },
                          child: const Text(
                            'Progress',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20
                            ),
                          ),
                        ),
                      ], 
                    ), 
                  ),
                ), 
              ], 
            ), 
          ), 
        ), 
      ), 
      backgroundColor: const Color(0xFF8D6EA5), 
      body: SafeArea(
        child: Center(
          child: Padding( padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 20), 
              child: Row( 
                children: [ 
                  OutlinedButton( 
                    onPressed: () {
                      Navigator.pushReplacement(
                        context, 
                        MaterialPageRoute(
                          builder: (context) => Comparison(),
                        ),
                      );
                    }, 
                    style: OutlinedButton.styleFrom( 
                      backgroundColor: Color(0xFFFFEDB2), 
                      minimumSize: const Size(250, 250), 
                      shape: RoundedRectangleBorder( 
                        borderRadius: BorderRadius.circular(20), 
                      ), 
                    ), 
                    child: const Text( 
                      'Drag and Drop', 
                      style: TextStyle( 
                        color: Colors.black, 
                        fontSize: 20 
                      ), 
                    ), 
                  ), 
                  const Spacer(), 
                  OutlinedButton( 
                    onPressed: () {
                      Navigator.pushReplacement(
                        context, 
                        MaterialPageRoute(
                          builder: (context) => DragGame2(),
                        ),
                      );
                    }, 
                    style: OutlinedButton.styleFrom( 
                      backgroundColor: Color(0xFFFFEDB2), 
                      minimumSize: const Size(250, 250), 
                      shape: RoundedRectangleBorder( 
                        borderRadius: BorderRadius.circular(20), 
                      ), 
                    ), 
                    child: const Text( 
                      'Drag and Drop 2', 
                      style: TextStyle( 
                        color: Colors.black, 
                        fontSize: 20 
                      ), 
                    ), 
                  ), 
                  const Spacer(), 
                  OutlinedButton( 
                    onPressed: () {}, 
                    style: OutlinedButton.styleFrom( 
                      backgroundColor: Color(0xFFFFEDB2), 
                      minimumSize: const Size(250, 250), 
                      shape: RoundedRectangleBorder( 
                        borderRadius: BorderRadius.circular(20), 
                      ), 
                    ), 
                    child: const Text( 
                      'Speak', 
                      style: TextStyle( 
                        color: Colors.black, 
                        fontSize: 20 
                      ), 
                    ), 
                  ), 
                ], 
              ),  
          ), 
        ), 
      ), 
    ); 
  } 
}