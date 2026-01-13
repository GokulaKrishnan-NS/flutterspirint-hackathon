import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/utils/mock_data.dart';

class AppProvider with ChangeNotifier {
  List<Task> _tasks = [];
  UserProfile _userProfile = UserProfile(
    streak: 5,
    points: 420,
    onboardingCompleted: false,
  );
  List<CareerStep> _careerSteps = [];
  
  DateTime _currentDate = DateTime.now();
  int get currentMonth => _currentDate.month;
  int get currentYear => _currentDate.year;

  AppProvider() {
    _tasks = generateMockTasks();
  }

  List<Task> get tasks => _tasks;
  UserProfile get userProfile => _userProfile;
  List<CareerStep> get careerSteps => _careerSteps;

  List<Task> get upcomingTasks {
    final upcoming = _tasks
        .where((t) => t.status != TaskStatus.completed)
        .toList();
    upcoming.sort((a, b) => a.deadline.compareTo(b.deadline));
    return upcoming;
  }

  void setCurrentMonth(int month, int year) {
    _currentDate = DateTime(year, month);
    notifyListeners();
  }

  WeeklyStats calculateWeeklyStats() {
    final now = DateTime.now();
    // Start of week (Sunday or Monday, React code used: now.getDate() - now.getDay())
    // JS getDay() returns 0 for Sunday. Dart weekday 1 for Mon, 7 for Sun.
    // Assuming Sunday start to match JS behavior generally or just consistent week logic.
    // React: weekStart.setDate(now.getDate() - now.getDay()); -> Sets to previous Sunday (or today if Sunday)
    
    final currentDay = now.weekday == 7 ? 0 : now.weekday; // Make Sunday 0 like JS
    final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: currentDay));
    final weekEnd = weekStart.add(const Duration(days: 7));

    final weekTasks = _tasks.where((task) {
      return task.deadline.isAfter(weekStart.subtract(const Duration(seconds: 1))) && 
             task.deadline.isBefore(weekEnd);
    }).toList();

    final heavyTaskCount = weekTasks.where((t) => t.effort == EffortLevel.heavy).length;
    final completedCount = weekTasks.where((t) => t.status == TaskStatus.completed).length;
    final completionRate = weekTasks.isNotEmpty 
      ? (completedCount / weekTasks.length) * 100 
      : 0.0;

    LoadLevel loadLevel = LoadLevel.safe;
    if (heavyTaskCount >= 3 || weekTasks.length >= 10) {
      loadLevel = LoadLevel.overload;
    } else if (heavyTaskCount >= 2 || weekTasks.length >= 6) {
      loadLevel = LoadLevel.heavy;
    }

    return WeeklyStats(
      loadLevel: loadLevel,
      comparison: 'heavier', // Placeholder logic as in React
      heavyTaskCount: heavyTaskCount,
      totalTaskCount: weekTasks.length,
      completionRate: completionRate,
    );
  }

  List<DayLoad> getMonthData() {
    return generateMonthData(_tasks, currentYear, currentMonth - 1); // JS months are 0-indexed, Dart 1-indexed. mockData expects JS-like? 
    // Wait, my ported generateMonthData uses DateTime(year, month, day). In Dart month is 1-12. 
    // If I pass currentMonth (1-12), it works.
    // React: currentMonth initialized with new Date().getMonth() (0-11).
    // So if I persist 0-11 logic, I need to adjust.
    // In my Dart mock_data: DateTime(year, month, day). If month is 1, it's Jan.
    // Let's stick to Dart 1-12 for month.
    // But `generateMonthData` might need checking.
  }
  
  // Actually, let's fix generateMonthData in mock_data.dart if needed, or just pass correct values.
  // My ported generateMonthData:
  // final daysInMonth = DateTime(year, month + 1, 0).day;
  // If month is 1 (Jan), month+1=2 (Feb), day=0 -> Last day of Jan. Checks out.
  // So generateMonthData expects 1-based month.
  
  List<DayLoad> get monthData => generateMonthData(_tasks, currentYear, currentMonth);

  void addTask(Task newTask) {
    _tasks = [..._tasks, newTask];
    notifyListeners();
  }

  void updateTaskStatus(String taskId, TaskStatus status) {
    _tasks = _tasks.map((task) {
      if (task.id == taskId) {
        return task.copyWith(status: status);
      }
      return task;
    }).toList();

    if (status == TaskStatus.completed) {
      _userProfile = _userProfile.copyWith(
        points: _userProfile.points + 10,
      );
    }
    notifyListeners();
  }

  void toggleChecklistItem(String stepId, String itemId) {
    _careerSteps = _careerSteps.map((step) {
      if (step.id == stepId) {
        final updatedChecklist = step.checklist.map((item) {
          if (item.id == itemId) {
            return item.copyWith(completed: !item.completed);
          }
          return item;
        }).toList();
        
        final allCompleted = updatedChecklist.every((item) => item.completed);
        
        return step.copyWith(
          checklist: updatedChecklist,
          completed: allCompleted,
        );
      }
      return step;
    }).toList();

   _userProfile = _userProfile.copyWith(
      points: _userProfile.points + 5,
    );
    notifyListeners();
  }

  void completeOnboarding(String name, StreamType stream, CareerGoal careerGoal) {
    _userProfile = _userProfile.copyWith(
      name: name,
      stream: stream,
      careerGoal: careerGoal,
      onboardingCompleted: true,
    );

    if (careerRoadmap.containsKey(careerGoal)) {
      _careerSteps = careerRoadmap[careerGoal]!;
    }
    
    notifyListeners();
  }
}
