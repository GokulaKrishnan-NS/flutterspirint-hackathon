import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import 'add_task_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/streak_counter.dart';
import '../widgets/weekly_load_meter.dart';
import '../widgets/reference_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await StorageService.loadTasks();
    final profileMap = await StorageService.loadUserProfile();
    UserProfile? profile;
    if (profileMap != null) {
      profile = UserProfile.fromJson(profileMap);
    }

    if (mounted) {
      setState(() {
        _tasks = tasks;
        _userProfile = profile;
      });
    }
  }

  Future<void> _addTask() async {
    final result = await Navigator.of(context).push<Task>(
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (result != null) {
      setState(() => _tasks.add(result));
      await StorageService.saveTasks(_tasks);
      // Update profile activity/streak if needed (logic from App.tsx can be in a centralized service)
      // For now, reload profile to catch any updates
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Calculate Load
    final now = DateTime.now();
    // Dart weekday 1=Mon, 7=Sun.
    // Adjust logic: React `weekStart` puts Sunday as start.
    // Let's assume standard ISO week for consistency or match React. React uses 0=Sunday.
    
    // Logic port
    final jsDay = now.weekday == 7 ? 0 : now.weekday; // 0-6
    final weekStartTime = DateTime(now.year, now.month, now.day).subtract(Duration(days: jsDay));
    final weekEndTime = weekStartTime.add(const Duration(days: 7));
    
    final lastWeekStartTime = weekStartTime.subtract(const Duration(days: 7));

    final thisWeekTasks = _tasks.where((t) {
      return t.deadline.isAtSameMomentAs(weekStartTime) || 
             (t.deadline.isAfter(weekStartTime) && t.deadline.isBefore(weekEndTime)) && 
             t.status != TaskStatus.completed;
    });

    final lastWeekTasks = _tasks.where((t) {
      return t.deadline.isAtSameMomentAs(lastWeekStartTime) ||
             (t.deadline.isAfter(lastWeekStartTime) && t.deadline.isBefore(weekStartTime)) &&
             t.status != TaskStatus.completed;
    });

    int calcLoad(Iterable<Task> tasks) {
      int sum = 0;
      for (var t in tasks) {
        if (t.effortLevel == EffortLevel.light) sum += 1;
        if (t.effortLevel == EffortLevel.medium) sum += 2;
        if (t.effortLevel == EffortLevel.heavy) sum += 3;
      }
      return sum;
    }

    final thisWeekLoad = calcLoad(thisWeekTasks);
    final lastWeekLoad = calcLoad(lastWeekTasks);

    // Trend
    String trendText;
    Color trendColor;
    IconData trendIcon;

    if (thisWeekLoad > lastWeekLoad) {
      trendText = 'heavier than last week';
      trendColor = AppTheme.red500;
      trendIcon = Icons.trending_up;
    } else if (thisWeekLoad < lastWeekLoad) {
      trendText = 'lighter than last week';
      trendColor = AppTheme.green500;
      trendIcon = Icons.trending_down;
    } else {
      trendText = 'same as last week';
      trendColor = AppTheme.slate600;
      trendIcon = Icons.remove;
    }

    // Upcoming
    final threeDaysFromNow = now.add(const Duration(days: 3));
    final upcoming = _tasks.where((t) {
      return t.deadline.isAfter(now.subtract(const Duration(days: 1))) && 
             t.deadline.isBefore(threeDaysFromNow) && 
             t.status != TaskStatus.completed;
    }).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    
    final upcomingTop3 = upcoming.take(3).toList();

    return Scaffold(
      backgroundColor: Colors.transparent, // Handled by RootScreen container
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Hello! 👋', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                  const SizedBox(height: 4),
                  const Text("Here's your load at a glance", style: TextStyle(color: AppTheme.slate500)),
                ],
              ),
              if (_userProfile != null)
                StreakCounter(streak: _userProfile!.streak, points: _userProfile!.points),
            ],
          ),
          const SizedBox(height: 24),

          // Weekly Load Card
          ReferenceCard(
            child: Column(
              children: [
                 const Align(
                   alignment: Alignment.centerLeft,
                   child: Text("Weekly Load Meter", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.slate800)),
                 ),
                 const SizedBox(height: 24),
                 WeeklyLoadMeter(load: thisWeekLoad),
                 const SizedBox(height: 24),
                 
                 // Trend
                 Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Icon(trendIcon, size: 16, color: trendColor),
                     const SizedBox(width: 4),
                     Text("This week is $trendText", style: TextStyle(color: AppTheme.slate600)),
                   ],
                 ),
                 const SizedBox(height: 24),

                 // Add Task Button
                 SizedBox(
                   width: double.infinity,
                   child: ElevatedButton.icon(
                     onPressed: _addTask,
                     icon: const Icon(Icons.add, color: Colors.white),
                     label: const Text("Add Task", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: AppTheme.indigo600,
                       foregroundColor: Colors.white,
                       padding: const EdgeInsets.symmetric(vertical: 16),
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                       elevation: 0,
                     ),
                   ),
                 )
              ],
            ),
          ),

          // Coming Up Soon
          if (upcomingTop3.isNotEmpty)
            ReferenceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("Coming Up Soon", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.slate800)),
                   const SizedBox(height: 16),
                   ...upcomingTop3.map((t) {
                     final daysUntil = t.deadline.difference(DateTime(now.year, now.month, now.day)).inDays;
                     String dayString = daysUntil == 0 ? 'Today' : daysUntil == 1 ? 'Tomorrow' : '${daysUntil}d';
                     
                     Color badgeBg = AppTheme.slate100;
                     Color badgeText = AppTheme.slate600;
                     if (t.effortLevel == EffortLevel.light) { badgeBg = AppTheme.green500.withValues(alpha: 0.1); badgeText = AppTheme.green500; }
                     if (t.effortLevel == EffortLevel.medium) { badgeBg = AppTheme.yellow500.withValues(alpha: 0.1); badgeText = AppTheme.yellow500.withValues(alpha: 0.8); } // Darker yellow
                     if (t.effortLevel == EffortLevel.heavy) { badgeBg = AppTheme.red500.withValues(alpha: 0.1); badgeText = AppTheme.red500; }

                     return Padding(
                       padding: const EdgeInsets.only(bottom: 12.0),
                       child: Row(
                         children: [
                           Expanded(
                             child: Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 Text(t.title, style: const TextStyle(fontWeight: FontWeight.w500, color: AppTheme.slate800)),
                                 Text(t.subject, style: const TextStyle(fontSize: 12, color: AppTheme.slate500)),
                               ],
                             ),
                           ),
                           Container(
                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                             decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(12)),
                             child: Text(t.effortLevel.name, style: TextStyle(fontSize: 10, color: badgeText, fontWeight: FontWeight.bold)),
                           ),
                           const SizedBox(width: 8),
                           Text(dayString, style: const TextStyle(color: AppTheme.slate600, fontSize: 12)),
                         ],
                       ),
                     );
                   })
                ],
              ),
            ),
        ],
      ),
    );
  }
}
