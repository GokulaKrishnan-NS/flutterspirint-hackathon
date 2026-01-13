import 'package:flutter/material.dart';
import '../models/task.dart';

/// Small tile to display a Task with action buttons.
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;

  const TaskTile({super.key, required this.task, this.onStart, this.onComplete});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.title),
      subtitle: Text('${task.subject} • due ${_fmt(task.deadline)} • ${task.effortLevel.name}'),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (task.status != TaskStatus.inProgress && task.status != TaskStatus.completed)
          IconButton(icon: const Icon(Icons.play_arrow), onPressed: onStart),
        if (task.status != TaskStatus.completed)
          IconButton(icon: const Icon(Icons.check), onPressed: onComplete),
        if (task.status == TaskStatus.completed) const Icon(Icons.emoji_events, color: Colors.amber),
      ]),
    );
  }

  String _fmt(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
