import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Simple persistence using SharedPreferences to store the task list and small settings.
class StorageService {
  static const _tasksKey = 'tasks_v1';
  static const _streamKey = 'selected_stream';
  static const _goalKey = 'selected_goal';
  static const _profileKey = 'user_profile_v1';

  // Save list of tasks
  static Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tasksKey, Task.listToJson(tasks));
  }

  // Load list of tasks
  static Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_tasksKey);
    if (json == null || json.isEmpty) return [];
    try {
      return Task.listFromJson(json);
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveStream(String stream) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_streamKey, stream);
  }

  static Future<String?> loadStream() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_streamKey);
  }

  static Future<void> saveGoal(String goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalKey, goal);
  }

  static Future<String?> loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_goalKey);
  }

  // UserProfile storage
  static Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile));
  }

  static Future<Map<String, dynamic>?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_profileKey);
    if (s == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(s) as Map);
    } catch (_) {
      return null;
    }
  }
}
