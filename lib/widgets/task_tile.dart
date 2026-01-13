import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback? onStart;
  final VoidCallback? onComplete;

  const TaskTile({super.key, required this.task, this.onStart, this.onComplete});

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status == TaskStatus.completed;
    
    return InkWell(
      onTap: onComplete, // Simplification: clicking the whole row completes/toggles
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: isCompleted ? Colors.black54 : Colors.grey[400],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: task.title,
                      style: TextStyle(
                        fontSize: 15,
                        color: isCompleted ? Colors.grey : Colors.black87,
                        decoration: isCompleted ? TextDecoration.lineThrough : null,
                        fontFamily: 'Inter', // Fallback or rely on theme
                      ),
                    ),
                    if (task.subject.isNotEmpty)
                      TextSpan(
                        text: '  ${task.subject}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                          fontStyle: FontStyle.italic,
                           decoration: null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
