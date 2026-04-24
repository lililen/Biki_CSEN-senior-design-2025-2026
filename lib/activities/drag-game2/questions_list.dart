import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'question_class.dart';

final List <Question> questions = [
  Question(
    question_pt1: 'The butterfly is ',
    question_pt2: 'the wheelbarrow',
    qSpanish_pt1: 'La mariposa está',
    qSpanish_pt2: 'La carretilla',
    answer: 'inside of',
    main_img: 'assets/images/whole_pic.png',
    wrong_ans: 'next to',
    answerSpanish: 'dentro de',
    wrongSpanish: 'a lado de',
    img1: 'assets/images/butterfly.png',
    img2: 'assets/images/wheelbarrow.png',
    //whole_ans: 'The butterfly is inside of the wheelbarrow'
  ),
  
  Question(
    question_pt1: 'The butterfly is ',
    question_pt2: 'the snail',
    qSpanish_pt1: 'La mariposa está',
    qSpanish_pt2: 'El caracol',
    answer: 'behind',
    main_img: 'assets/images/contextBehind.png',
    wrong_ans: 'in front of',
    answerSpanish: 'detrás',
    wrongSpanish: 'en frente de',
    img1: 'assets/images/butterfly.png',
    img2: 'assets/images/wheelbarrow.png',
  ),
];

