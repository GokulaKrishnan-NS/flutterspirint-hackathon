// ignore_for_file: constant_identifier_names

enum LoadLevel { safe, heavy, overload }

enum TaskStatus { not_started, in_progress, completed }

enum EffortLevel { light, medium, heavy }

enum StreamType { CSE, IT, ECE, MECH, CIVIL, OTHER }

enum CareerGoal {
  penetration_tester,
  software_developer,
  data_scientist,
  cloud_architect,
  devops_engineer,
  ml_engineer,
}

enum CareerLevel { beginner, intermediate, advanced }

class Task {
  final String id;
  final String title;
  final String subject;
  final DateTime deadline;
  final EffortLevel effort;
  final TaskStatus status;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.subject,
    required this.deadline,
    required this.effort,
    required this.status,
    required this.createdAt,
  });

  Task copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? deadline,
    EffortLevel? effort,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      deadline: deadline ?? this.deadline,
      effort: effort ?? this.effort,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DayLoad {
  final DateTime date;
  final LoadLevel loadLevel;
  final int taskCount;
  final List<Task> tasks;

  DayLoad({
    required this.date,
    required this.loadLevel,
    required this.taskCount,
    required this.tasks,
  });
}

class WeeklyStats {
  final LoadLevel loadLevel;
  final String comparison; // 'lighter', 'heavier', 'same'
  final int heavyTaskCount;
  final int totalTaskCount;
  final double completionRate;

  WeeklyStats({
    required this.loadLevel,
    required this.comparison,
    required this.heavyTaskCount,
    required this.totalTaskCount,
    required this.completionRate,
  });
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.unlockedAt,
  });
}

class UserProfile {
  final String? name;
  final StreamType? stream;
  final CareerGoal? careerGoal;
  final int streak;
  final int points;
  final bool onboardingCompleted;

  UserProfile({
    this.name,
    this.stream,
    this.careerGoal,
    required this.streak,
    required this.points,
    required this.onboardingCompleted,
  });

  UserProfile copyWith({
    String? name,
    StreamType? stream,
    CareerGoal? careerGoal,
    int? streak,
    int? points,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      name: name ?? this.name,
      stream: stream ?? this.stream,
      careerGoal: careerGoal ?? this.careerGoal,
      streak: streak ?? this.streak,
      points: points ?? this.points,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class ChecklistItem {
  final String id;
  final String task;
  final bool completed;

  ChecklistItem({
    required this.id,
    required this.task,
    required this.completed,
  });

  ChecklistItem copyWith({
    String? id,
    String? task,
    bool? completed,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      task: task ?? this.task,
      completed: completed ?? this.completed,
    );
  }
}

class CareerStep {
  final String id;
  final CareerLevel level;
  final String title;
  final String description;
  final String estimatedTime;
  final bool completed;
  final List<ChecklistItem> checklist;

  CareerStep({
    required this.id,
    required this.level,
    required this.title,
    required this.description,
    required this.estimatedTime,
    required this.completed,
    required this.checklist,
  });

  CareerStep copyWith({
    String? id,
    CareerLevel? level,
    String? title,
    String? description,
    String? estimatedTime,
    bool? completed,
    List<ChecklistItem>? checklist,
  }) {
    return CareerStep(
      id: id ?? this.id,
      level: level ?? this.level,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      completed: completed ?? this.completed,
      checklist: checklist ?? this.checklist,
    );
  }
}
