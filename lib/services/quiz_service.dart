import 'dart:convert';
import 'package:flutter/services.dart';

class Question {
  final String id;
  final String text;
  final String type; // 'mcq', 'boolean'
  final List<String> options;
  final String correctAnswer;

  Question({required this.id, required this.text, required this.type, required this.options, required this.correctAnswer});

  static Question fromJson(Map<String, dynamic> json) => Question(
        id: json['id'],
        text: json['text'],
        type: json['type'],
        options: List<String>.from(json['options']),
        correctAnswer: json['correctAnswer'],
      );
}

class Quiz {
  final String id;
  final String stream;
  final String title;
  final List<Question> questions;

  Quiz({required this.id, required this.stream, required this.title, required this.questions});

  static Quiz fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'],
        stream: json['stream'],
        title: json['title'],
        questions: (json['questions'] as List).map((q) => Question.fromJson(q)).toList(),
      );
}

class QuizService {
  static List<Quiz> _quizzes = [];

  static Future<void> loadQuizzes() async {
    try {
      final String response = await rootBundle.loadString('assets/data/quizzes.json');
      final data = json.decode(response);
      _quizzes = (data['quizzes'] as List).map((q) => Quiz.fromJson(q)).toList();
    } catch (e) {
      // print('Error loading quizzes: $e');
      _quizzes = [];
    }
  }

  static List<Quiz> getQuizzesForStream(String stream) {
    return _quizzes.where((q) => q.stream == stream).toList();
  }
}
