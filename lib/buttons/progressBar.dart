import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget{
  final int current;
  final int total;

  const ProgressBar({
    Key? key,
    required this.current,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context){
    return Padding(
      padding: const EdgeInsets.only(top:20),
      child: Center(
        child: SizedBox(
          width: 300,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: current / total,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.3),
              color: Color(0xFF714CAD),
            ),
          ),
        ),
      ),
    );
  }
}