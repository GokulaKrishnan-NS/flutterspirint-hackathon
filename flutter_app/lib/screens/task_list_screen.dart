import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  TaskStatus? _filter; // null for 'all', or specific status

  Color _getEffortBgColor(EffortLevel effort) {
    switch (effort) {
      case EffortLevel.light:
        return const Color(0xFFD1FAE5);
      case EffortLevel.medium:
        return const Color(0xFFFEF3C7);
      case EffortLevel.heavy:
        return const Color(0xFFFEE2E2);
    }
  }

  Color _getEffortTextColor(EffortLevel effort) {
    switch (effort) {
      case EffortLevel.light:
        return const Color(0xFF047857);
      case EffortLevel.medium:
        return const Color(0xFFB45309);
      case EffortLevel.heavy:
        return const Color(0xFFB91C1C);
    }
  }

  Color _getStatusBgColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return const Color(0xFFDCFCE7);
      case TaskStatus.in_progress:
        return const Color(0xFFDBEAFE);
      case TaskStatus.not_started:
        return const Color(0xFFF3F4F6);
    }
  }
   Color _getStatusTextColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return const Color(0xFF15803D);
      case TaskStatus.in_progress:
        return const Color(0xFF1D4ED8);
      case TaskStatus.not_started:
        return const Color(0xFF374151);
    }
  }

  Widget _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.completed:
        return const Icon(LucideIcons.checkCircle2, size: 20, color: Color(0xFF16A34A));
      case TaskStatus.in_progress:
        return const Icon(LucideIcons.playCircle, size: 20, color: Color(0xFF2563EB));
      case TaskStatus.not_started:
        return const Icon(LucideIcons.circle, size: 20, color: Color(0xFF9CA3AF));
    }
  }

  TaskStatus _cycleStatus(TaskStatus current) {
    switch (current) {
      case TaskStatus.not_started:
        return TaskStatus.in_progress;
      case TaskStatus.in_progress:
        return TaskStatus.completed;
      case TaskStatus.completed:
        return TaskStatus.not_started;
    }
  }

  String _formatDeadline(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final days = target.difference(today).inDays;

    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days < 0) return '${days.abs()} days overdue';
    return '$days days left';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final tasks = provider.tasks;

    final filteredTasks = _filter == null 
        ? tasks 
        : tasks.where((t) => t.status == _filter).toList();

    filteredTasks.sort((a, b) {
      if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) return 1;
      if (a.status != TaskStatus.completed && b.status == TaskStatus.completed) return -1;
      return a.deadline.compareTo(b.deadline);
    });

    final stats = {
      'total': tasks.length,
      'notStarted': tasks.where((t) => t.status == TaskStatus.not_started).length,
      'inProgress': tasks.where((t) => t.status == TaskStatus.in_progress).length,
      'completed': tasks.where((t) => t.status == TaskStatus.completed).length,
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task List',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Track your progress',
                style: TextStyle(color: Color(0xFF717182)),
              ),
              const SizedBox(height: 24),

              // Stats Grid
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard('${stats['total']}', 'Total', Colors.black),
                  _buildStatCard('${stats['notStarted']}', 'Not Started', const Color(0xFF6B7280)),
                  _buildStatCard('${stats['inProgress']}', 'In Progress', const Color(0xFF3B82F6)),
                  _buildStatCard('${stats['completed']}', 'Done', const Color(0xFF10B981)),
                ],
              ),
              const SizedBox(height: 24),

              // Filters
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterButton('All', null),
                    const SizedBox(width: 8),
                    _buildFilterButton('Not Started', TaskStatus.not_started),
                    const SizedBox(width: 8),
                    _buildFilterButton('In Progress', TaskStatus.in_progress),
                    const SizedBox(width: 8),
                    _buildFilterButton('Completed', TaskStatus.completed),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Task List
              filteredTasks.isEmpty 
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48.0),
                        child: Column(
                          children: [
                            const Text('📝', style: TextStyle(fontSize: 64)),
                            const SizedBox(height: 16),
                            Text(
                              _filter == null 
                                  ? 'No tasks yet' 
                                  : 'No ${_filter!.name.replaceAll('_', ' ')} tasks',
                              style: const TextStyle(color: Color(0xFF717182)),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTasks.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: InkWell(
                            onTap: () {
                              // Maybe show details?
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                                decoration: BoxDecoration(
                                    border: Border(
                                        left: BorderSide(
                                            color: task.status == TaskStatus.in_progress
                                                ? const Color(0xFF4F46E5)
                                                : Colors.transparent,
                                            width: 4,
                                        ),
                                    ),
                                ),
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        IconButton(
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            icon: _getStatusIcon(task.status),
                                            onPressed: () {
                                                provider.updateTaskStatus(task.id, _cycleStatus(task.status));
                                            },
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                            Expanded(
                                                                child: Text(
                                                                    task.title,
                                                                    style: TextStyle(
                                                                        fontWeight: FontWeight.w600,
                                                                        decoration: task.status == TaskStatus.completed
                                                                            ? TextDecoration.lineThrough
                                                                            : null,
                                                                        color: task.status == TaskStatus.completed
                                                                            ? const Color(0xFF9CA3AF)
                                                                            : null,
                                                                    ),
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                                decoration: BoxDecoration(
                                                                    color: _getEffortBgColor(task.effort),
                                                                    borderRadius: BorderRadius.circular(12),
                                                                    border: Border.all(color: _getEffortBgColor(task.effort)),
                                                                ),
                                                                child: Text(
                                                                    task.effort.name,
                                                                    style: TextStyle(
                                                                        color: _getEffortTextColor(task.effort),
                                                                        fontSize: 12,
                                                                        fontWeight: FontWeight.w500,
                                                                    ),
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                        task.subject,
                                                        style: const TextStyle(color: Color(0xFF717182), fontSize: 14),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                            Row(
                                                                children: [
                                                                    const Icon(LucideIcons.clock, size: 14, color: Color(0xFF9CA3AF)),
                                                                    const SizedBox(width: 4),
                                                                    Text(
                                                                        _formatDeadline(task.deadline),
                                                                        style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                                                                    ),
                                                                ],
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                                decoration: BoxDecoration(
                                                                    color: _getStatusBgColor(task.status),
                                                                    borderRadius: BorderRadius.circular(12),
                                                                ),
                                                                child: Text(
                                                                    task.status.name.replaceAll('_', ' '),
                                                                    style: TextStyle(
                                                                        color: _getStatusTextColor(task.status),
                                                                        fontSize: 12,
                                                                        fontWeight: FontWeight.w500,
                                                                    ),
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ],
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF717182), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, TaskStatus? status) {
    final isSelected = _filter == status;
    Color bgColor = isSelected ? const Color(0xFF4F46E5) : Colors.transparent;
    Color textColor = isSelected ? Colors.white : Colors.black;
    Color borderColor = isSelected ? Colors.transparent : Colors.grey[300]!;

    if (isSelected && status != null) {
        if (status == TaskStatus.not_started) bgColor = const Color(0xFF6B7280);
        if (status == TaskStatus.in_progress) bgColor = const Color(0xFF3B82F6);
        if (status == TaskStatus.completed) bgColor = const Color(0xFF10B981);
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = status;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
