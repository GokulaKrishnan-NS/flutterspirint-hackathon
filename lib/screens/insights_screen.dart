import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/load_service.dart';

class InsightsScreen extends StatelessWidget {
  final List<Task> tasks;

  const InsightsScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final daily = LoadService.dailyLoad(tasks);
    final now = DateTime.now();
    final within48 = tasks.where((t) => t.deadline.difference(now).inHours <= 48 && t.effortLevel == EffortLevel.heavy).length;
    final weekStart = DateTime(now.year, now.month, now.day);
    final thisWeek = LoadService.weeklyScore(daily, weekStart);
    final lastWeek = LoadService.weeklyScore(daily, weekStart.subtract(const Duration(days: 7)));

    final List<String> insights = [];
    if (within48 > 0) insights.add('$within48 heavy tasks due within 48 hours');
    if (thisWeek > lastWeek) insights.add('This week is heavier than last week');
    if (insights.isEmpty) insights.add('No special alerts — keep steady progress');

    // Priority suggestion: nearest deadline, then highest effort
    final List<Task> sorted = List.from(tasks)
      ..sort((a, b) {
        final da = a.deadline.compareTo(b.deadline);
        if (da != 0) return da;
        return LoadService.effortToLoad(b.effortLevel).compareTo(LoadService.effortToLoad(a.effortLevel));
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Smart Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...insights.map((s) => ListTile(title: Text(s))),
          const Divider(),
          const Text('Suggested Priority', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...sorted.take(5).map((t) => ListTile(title: Text(t.title), subtitle: Text('Due ${t.deadline} • ${t.effortLevel.name}')))
        ]),
      ),
    );
  }
}
