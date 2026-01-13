import 'package:flutter_app/models/types.dart';

List<Task> generateMockTasks() {
  final today = DateTime.now();
  
  return [
    Task(
      id: '1',
      title: 'Data Structures Assignment',
      subject: 'Computer Science',
      deadline: today.add(const Duration(days: 2)),
      effort: EffortLevel.heavy,
      status: TaskStatus.in_progress,
      createdAt: today.subtract(const Duration(days: 3)),
    ),
    Task(
      id: '2',
      title: 'Network Security Lab',
      subject: 'Cybersecurity',
      deadline: today.add(const Duration(days: 1)),
      effort: EffortLevel.heavy,
      status: TaskStatus.not_started,
      createdAt: today.subtract(const Duration(days: 2)),
    ),
    Task(
      id: '3',
      title: 'Read Chapter 5',
      subject: 'Operating Systems',
      deadline: today.add(const Duration(days: 3)),
      effort: EffortLevel.light,
      status: TaskStatus.completed,
      createdAt: today.subtract(const Duration(days: 5)),
    ),
    Task(
      id: '4',
      title: 'Complete Web App Project',
      subject: 'Web Development',
      deadline: today.add(const Duration(days: 5)),
      effort: EffortLevel.heavy,
      status: TaskStatus.in_progress,
      createdAt: today.subtract(const Duration(days: 7)),
    ),
    Task(
      id: '5',
      title: 'Python Practice Problems',
      subject: 'Programming',
      deadline: today.add(const Duration(days: 4)),
      effort: EffortLevel.medium,
      status: TaskStatus.not_started,
      createdAt: today.subtract(const Duration(days: 1)),
    ),
    Task(
      id: '6',
      title: 'Database Design Report',
      subject: 'Database Systems',
      deadline: today.add(const Duration(days: 6)),
      effort: EffortLevel.medium,
      status: TaskStatus.not_started,
      createdAt: today.subtract(const Duration(days: 4)),
    ),
  ];
}

DayLoad calculateDayLoad(List<Task> tasks, DateTime date) {
  final dayTasks = tasks.filter((task) {
    return task.deadline.year == date.year &&
           task.deadline.month == date.month &&
           task.deadline.day == date.day;
  }).toList();
  
  final heavyCount = dayTasks.where((t) => t.effort == EffortLevel.heavy).length;
  final mediumCount = dayTasks.where((t) => t.effort == EffortLevel.medium).length;
  
  LoadLevel loadLevel = LoadLevel.safe;
  
  if (heavyCount >= 2 || (heavyCount == 1 && mediumCount >= 2)) {
    loadLevel = LoadLevel.overload;
  } else if (heavyCount == 1 || mediumCount >= 2) {
    loadLevel = LoadLevel.heavy;
  }
  
  return DayLoad(
    date: date,
    loadLevel: loadLevel,
    taskCount: dayTasks.length,
    tasks: dayTasks,
  );
}

List<DayLoad> generateMonthData(List<Task> tasks, int year, int month) {
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final monthData = <DayLoad>[];
  
  for (int day = 1; day <= daysInMonth; day++) {
    final date = DateTime(year, month, day);
    monthData.add(calculateDayLoad(tasks, date));
  }
  
  return monthData;
}

final List<Achievement> mockAchievements = [
  Achievement(
    id: '1',
    title: 'First Step',
    description: 'Completed your first task',
    icon: '🎯',
    unlockedAt: DateTime.now(),
  ),
  Achievement(
    id: '2',
    title: '5-Day Streak',
    description: 'Maintained a 5-day streak',
    icon: '🔥',
    unlockedAt: DateTime.now(),
  ),
  Achievement(
    id: '3',
    title: 'Week Warrior',
    description: 'Completed all tasks in a week',
    icon: '⚔️',
  ),
  Achievement(
    id: '4',
    title: 'Heavy Lifter',
    description: 'Completed 10 heavy tasks',
    icon: '💪',
  ),
  Achievement(
    id: '5',
    title: 'Early Bird',
    description: 'Completed a task before deadline',
    icon: '🦅',
    unlockedAt: DateTime.now(),
  ),
];

final Map<CareerGoal, List<CareerStep>> careerRoadmap = {
  CareerGoal.penetration_tester: [
    CareerStep(
      id: '1',
      level: CareerLevel.beginner,
      title: 'Fundamentals',
      description: 'Learn networking and Linux basics',
      estimatedTime: '3 months',
      completed: true,
      checklist: [
        ChecklistItem(id: '1-1', task: 'Complete Linux command line basics', completed: true),
        ChecklistItem(id: '1-2', task: 'Understand TCP/IP networking', completed: true),
        ChecklistItem(id: '1-3', task: 'Learn basic scripting (Bash/Python)', completed: false),
      ],
    ),
    CareerStep(
      id: '2',
      level: CareerLevel.intermediate,
      title: 'Security Concepts',
      description: 'Master ethical hacking techniques',
      estimatedTime: '6 months',
      completed: false,
      checklist: [
        ChecklistItem(id: '2-1', task: 'Study OWASP Top 10', completed: false),
        ChecklistItem(id: '2-2', task: 'Practice on HackTheBox', completed: false),
        ChecklistItem(id: '2-3', task: 'Learn web application security', completed: false),
      ],
    ),
    CareerStep(
      id: '3',
      level: CareerLevel.advanced,
      title: 'Certification & Practice',
      description: 'Get certified and build portfolio',
      estimatedTime: '12 months',
      completed: false,
      checklist: [
        ChecklistItem(id: '3-1', task: 'Complete CEH or OSCP certification', completed: false),
        ChecklistItem(id: '3-2', task: 'Participate in bug bounty programs', completed: false),
        ChecklistItem(id: '3-3', task: 'Build professional portfolio', completed: false),
      ],
    ),
  ],
  CareerGoal.software_developer: [
    CareerStep(
      id: '1',
      level: CareerLevel.beginner,
      title: 'Programming Basics',
      description: 'Master a programming language',
      estimatedTime: '4 months',
      completed: false,
      checklist: [
        ChecklistItem(id: '1-1', task: 'Learn JavaScript/Python fundamentals', completed: false),
        ChecklistItem(id: '1-2', task: 'Understand data structures', completed: false),
        ChecklistItem(id: '1-3', task: 'Practice algorithm problems', completed: false),
      ],
    ),
    CareerStep(
      id: '2',
      level: CareerLevel.intermediate,
      title: 'Full Stack Development',
      description: 'Build complete applications',
      estimatedTime: '6 months',
      completed: false,
      checklist: [
        ChecklistItem(id: '2-1', task: 'Learn React/Angular/Vue', completed: false),
        ChecklistItem(id: '2-2', task: 'Master Node.js/Django backend', completed: false),
        ChecklistItem(id: '2-3', task: 'Work with databases (SQL/NoSQL)', completed: false),
      ],
    ),
    CareerStep(
      id: '3',
      level: CareerLevel.advanced,
      title: 'Production & Portfolio',
      description: 'Deploy real-world projects',
      estimatedTime: '8 months',
      completed: false,
      checklist: [
        ChecklistItem(id: '3-1', task: 'Build 3+ portfolio projects', completed: false),
        ChecklistItem(id: '3-2', task: 'Learn CI/CD and DevOps basics', completed: false),
        ChecklistItem(id: '3-3', task: 'Contribute to open source', completed: false),
      ],
    ),
  ],
};

extension IterableFilter<T> on Iterable<T> {
    Iterable<T> filter(bool Function(T) test) {
        return where(test);
    }
}
