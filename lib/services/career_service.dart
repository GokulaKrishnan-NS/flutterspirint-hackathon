import 'dart:convert';
import 'package:flutter/services.dart';

class CareerService {
  static Map<String, dynamic>? _roadmapData;

  static Future<void> loadRoadmap() async {
    if (_roadmapData != null) return;
    try {
      final String response = await rootBundle.loadString('assets/data/career_roadmap.json');
      _roadmapData = json.decode(response);
    } catch (e) {
      // print('Error loading career roadmap: $e');
      _roadmapData = {};
    }
  }

  static Map<String, List<String>> getRoadmapForRole(String role) {
    if (_roadmapData == null) return {};
    
    final data = _roadmapData![role] ?? _roadmapData!['Default'];
    if (data == null) return {};

    return {
      'beginner': List<String>.from(data['beginner'] ?? []),
      'intermediate': List<String>.from(data['intermediate'] ?? []),
      'advanced': List<String>.from(data['advanced'] ?? []),
    };
  }

  static List<String> get dailyTips => [
    'What did you learn today that you can apply tomorrow?',
    'Which skill are you actively improving this week?',
    'Have you helped someone learn something new recently?',
    'What problem-solving approach worked well for you today?',
    'How can you make your current project more efficient?',
    'What industry trend are you exploring this month?',
  ];

  static String getDailyTip() {
    return dailyTips[DateTime.now().day % dailyTips.length];
  }
}
