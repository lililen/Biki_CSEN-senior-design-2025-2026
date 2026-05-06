import 'package:flutter/material.dart';

class ProgressCircle extends StatelessWidget{
  final double progress;
  final String activityName;

  const ProgressCircle({
    super.key,
    required this.progress,
    required this.activityName,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                backgroundColor: Colors.white.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>( 
                  Color(0xFF5CFF5C),
                ),
              ),
            ),
            Text(
              "${(progress * 100).round()}%",
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),

        Text(
          activityName,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}