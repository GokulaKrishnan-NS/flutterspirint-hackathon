import '../models/task.dart';

class InsightAlert {
  final String title;
  final String description;
  final String type; // 'red', 'orange', 'green', 'blue'

  InsightAlert({
    required this.title,
    required this.description,
    required this.type,
  });
}

class InsightEngine {
  static List<InsightAlert> generateInsights(List<Task> tasks) {
    if (tasks.isEmpty) {
      return [
        InsightAlert(
          title: "Ready to start?", 
          description: "Add your first task to see insights.", 
          type: 'blue'
        )
      ];
    }

    final now = DateTime.now();
    final alerts = <InsightAlert>[];
    
    // 1. Heavy tasks due within 48 hours
    final twoDaysFromNow = now.add(const Duration(hours: 48));
    final heavyTasksSoon = tasks.where((t) {
      if (t.status == TaskStatus.completed) return false;
      return t.effortLevel == EffortLevel.heavy && 
             t.deadline.isAfter(now.subtract(const Duration(hours: 1))) && 
             t.deadline.isBefore(twoDaysFromNow);
    }).toList();

    if (heavyTasksSoon.isNotEmpty) {
      alerts.add(InsightAlert(
        title: '${heavyTasksSoon.length} heavy ${heavyTasksSoon.length == 1 ? 'task' : 'tasks'} due within 48 hours',
        description: 'Consider breaking them down into smaller steps',
        type: 'red',
      ));
    }

    // 2. Overloaded Days
    final dayLoads = <String, int>{};
    final dayTaskCounts = <String, int>{};

    for (var t in tasks) {
      if (t.status == TaskStatus.completed) continue;
      
      final key = "${t.deadline.year}-${t.deadline.month}-${t.deadline.day}";
      int load = 1;
      if (t.effortLevel == EffortLevel.medium) load = 2;
      if (t.effortLevel == EffortLevel.heavy) load = 3;

      dayLoads[key] = (dayLoads[key] ?? 0) + load;
      dayTaskCounts[key] = (dayTaskCounts[key] ?? 0) + 1;
    }

    String? overloadedDateKey;
    int maxLoad = 0;

    dayLoads.forEach((key, load) {
      if (load > 6) {
        // Find the earliest overloaded day or just take one
        if (overloadedDateKey == null) {
          overloadedDateKey = key;
          maxLoad = load;
        }
      }
    });

    if (overloadedDateKey != null) {
      final parts = overloadedDateKey!.split('-');
      final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final count = dayTaskCounts[overloadedDateKey];
      
      // Simple format
      final dayName = "${date.day}/${date.month}";
      
      alerts.add(InsightAlert(
        title: '$dayName is overloaded',
        description: '$count tasks with load of $maxLoad. Try to spread them out if possible',
        type: 'orange',
      ));
    }

    // 3. Completion Rate
    final completed = tasks.where((t) => t.status == TaskStatus.completed).length;
    final rate = (completed / tasks.length * 100).round();

    if (rate >= 70) {
      alerts.add(InsightAlert(
        title: 'Great progress! $rate% completion rate',
        description: "You're managing your workload really well",
        type: 'green',
      ));
    } else if (tasks.length > 5 && rate < 30) {
      alerts.add(InsightAlert(
        title: 'Focus on completing tasks',
        description: 'Try marking some tasks as in-progress to build momentum',
        type: 'blue',
      ));
    }

    // 4. Upcoming Week
    final weekFromNow = now.add(const Duration(days: 7));
    final upcoming = tasks.where((t) {
      if (t.status == TaskStatus.completed) return false;
      return t.deadline.isAfter(now) && t.deadline.isBefore(weekFromNow);
    }).length;

    if (upcoming > 0) {
      alerts.add(InsightAlert(
        title: '$upcoming ${upcoming == 1 ? 'task' : 'tasks'} due this week',
        description: 'Plan your time wisely to stay on track',
        type: 'blue',
      ));
    }

    // Default
    if (alerts.isEmpty) {
      alerts.add(InsightAlert(
        title: "You're doing great!",
        description: 'Your workload looks balanced right now',
        type: 'green',
      ));
    }

    return alerts;
  }
}
