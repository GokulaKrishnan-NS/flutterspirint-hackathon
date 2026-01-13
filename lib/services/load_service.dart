import 'package:flutter/material.dart';
import '../models/task.dart';

/// Converts effort levels to numeric load and computes daily/weekly scores.
class LoadService {
  // Map effort to numeric value
  static int effortToLoad(EffortLevel e) {
    switch (e) {
      case EffortLevel.light:
        return 1;
      case EffortLevel.medium:
        return 3;
      case EffortLevel.heavy:
        return 5;
    }
  }

  // Calculate load per day for a list of tasks
  static Map<DateTime, int> dailyLoad(List<Task> tasks, {DateTime? from}) {
    final Map<DateTime, int> map = {};
    final start = from ?? DateTime.now();
    final base = DateTime(start.year, start.month, start.day);

    for (var i = 0; i < 14; i++) {
      final d = base.add(Duration(days: i));
      map[d] = 0;
    }

    for (var t in tasks) {
      final d = DateTime(t.deadline.year, t.deadline.month, t.deadline.day);
      if (map.containsKey(d)) {
        map[d] = map[d]! + effortToLoad(t.effortLevel);
      }
    }
    return map;
  }

  // Weekly score: sum of loads for 7 days starting from `weekStart`.
  static int weeklyScore(Map<DateTime, int> daily, DateTime weekStart) {
    int sum = 0;
    final base = DateTime(weekStart.year, weekStart.month, weekStart.day);
    for (var i = 0; i < 7; i++) {
      final d = base.add(Duration(days: i));
      sum += daily[d] ?? 0;
    }
    return sum;
  }

  // Convert weekly score to status color
  static Color weeklyStatusColor(int score) {
    if (score <= 10) return Colors.green;
    if (score <= 20) return Colors.orange;
    return Colors.red;
  }

  // Simple comparison: this week heavier than last
  static bool isHeavierThanLastWeek(Map<DateTime, int> daily, DateTime weekStart) {
    final prev = weekStart.subtract(Duration(days: 7));
    final curScore = weeklyScore(daily, weekStart);
    final prevScore = weeklyScore(daily, prev);
    return curScore > prevScore;
  }
}
