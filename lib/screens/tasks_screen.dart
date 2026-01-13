import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await StorageService.loadTasks();
    if (mounted) {
      setState(() => _tasks = tasks);
    }
  }

  Future<void> _updateTask(Task task) async {
    // Cycle status
    if (task.status == TaskStatus.notStarted) {
      task.status = TaskStatus.inProgress;
    } else if (task.status == TaskStatus.inProgress) {
      task.status = TaskStatus.completed;
    } else {
      task.status = TaskStatus.notStarted;
    }
    
    // Save
    await StorageService.saveTasks(_tasks);
    setState(() {}); // Rebuild to sort/update UI
  }

  Future<void> _deleteTask(Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _tasks.removeWhere((t) => t.id == task.id);
      });
      await StorageService.saveTasks(_tasks);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort tasks
    final sortedTasks = List<Task>.from(_tasks)..sort((a, b) {
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) return 1;
      if (a.status != TaskStatus.completed && b.status == TaskStatus.completed) return -1;
      return a.deadline.compareTo(b.deadline);
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.only(bottom: 24.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('All Tasks', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                SizedBox(height: 4),
                Text("Track progress, not guilt", style: TextStyle(color: AppTheme.slate500)),
              ],
            ),
          ),

          if (sortedTasks.isEmpty)
             const Center(
               child: Padding(
                 padding: EdgeInsets.all(32.0),
                 child: Column(
                   children: [
                     Icon(Icons.assignment_outlined, size: 48, color: AppTheme.slate300),
                     SizedBox(height: 16),
                     Text("No tasks yet", style: TextStyle(fontSize: 18, color: AppTheme.slate400)),
                     Text("Add your first task to get started", style: TextStyle(color: AppTheme.slate300)),
                   ],
                 ),
               ),
             )
          else
            ...sortedTasks.map((task) {
              // Status Logic
              IconData statusIcon;
              Color statusColor;
              if (task.status == TaskStatus.notStarted) {
                statusIcon = Icons.circle_outlined;
                statusColor = AppTheme.slate400;
              } else if (task.status == TaskStatus.inProgress) {
                statusIcon = Icons.play_circle_outline;
                statusColor = AppTheme.indigo500;
              } else {
                statusIcon = Icons.check_circle_outline;
                statusColor = AppTheme.green500;
              }

              // Deadline logic
              final now = DateTime.now();
              final diff = task.deadline.difference(DateTime(now.year, now.month, now.day)).inDays;
              String dateText;
              Color dateColor;

              if (diff < 0) { dateText = 'Overdue'; dateColor = AppTheme.red500; }
              else if (diff == 0) { dateText = 'Today'; dateColor = AppTheme.orange500; }
              else if (diff == 1) { dateText = 'Tomorrow'; dateColor = AppTheme.yellow500; }
              else if (diff <= 7) { dateText = '$diff days'; dateColor = AppTheme.slate600; }
              else { dateText = '${task.deadline.month}/${task.deadline.day}'; dateColor = AppTheme.slate500; }

              // Effort logic
              // Effort logic
              Color effortColor;
              if (task.effortLevel == EffortLevel.light) {
                effortColor = AppTheme.green500;
              } else if (task.effortLevel == EffortLevel.medium) {
                effortColor = AppTheme.yellow500;
              } else {
                effortColor = AppTheme.red500;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))],
                  border: task.status == TaskStatus.inProgress ? Border.all(color: AppTheme.indigo100, width: 2) : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => _updateTask(task),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(statusIcon, color: statusColor, size: 28),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.slate800,
                              decoration: task.status == TaskStatus.completed ? TextDecoration.lineThrough : null,
                              decorationColor: AppTheme.slate300,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(task.subject, style: const TextStyle(fontSize: 12, color: AppTheme.slate500)),
                              const SizedBox(width: 8),
                              Container(width: 8, height: 8, decoration: BoxDecoration(color: effortColor, shape: BoxShape.circle)),
                              const SizedBox(width: 8),
                              Text(dateText, style: TextStyle(fontSize: 12, color: dateColor)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => _deleteTask(task),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(Icons.delete_outline, size: 20, color: AppTheme.slate400),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
