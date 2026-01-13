import 'dart:convert';

/// Represents a task with deadline and effort metadata.
class Task {
  String id;
  String title;
  String subject;
  DateTime deadline;
  EffortLevel effortLevel;
  TaskStatus status;

  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.subject,
    required this.deadline,
    this.effortLevel = EffortLevel.medium,
    this.status = TaskStatus.notStarted,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to JSON map for storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'deadline': deadline.toIso8601String(),
        'effortLevel': effortLevel.name,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  static Task fromJson(Map<String, dynamic> m) => Task(
        id: m['id'] as String,
        title: m['title'] as String,
        subject: m['subject'] as String,
        deadline: DateTime.parse(m['deadline'] as String),
        effortLevel: EffortLevel.values.firstWhere((e) => e.name == m['effortLevel']),
        status: TaskStatus.values.firstWhere((s) => s.name == m['status']),
        createdAt: m['createdAt'] != null ? DateTime.parse(m['createdAt'] as String) : null,
      );

  static List<Task> listFromJson(String jsonStr) {
    final parsed = json.decode(jsonStr) as List<dynamic>;
    return parsed.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJson(List<Task> list) => json.encode(list.map((t) => t.toJson()).toList());
}

enum EffortLevel { light, medium, heavy }

enum TaskStatus { notStarted, inProgress, completed }
