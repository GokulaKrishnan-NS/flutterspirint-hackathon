import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final tasks = provider.tasks;

    final now = DateTime.now();
    final twoDaysFromNow = now.add(const Duration(days: 2));

    final heavyTasksIn48Hours = tasks.where((task) {
      return task.effort == EffortLevel.heavy &&
             task.deadline.isBefore(twoDaysFromNow) &&
             task.status != TaskStatus.completed;
    }).length;

    final overdueTasks = tasks.where((task) {
      return task.deadline.isBefore(now) && task.status != TaskStatus.completed;
    }).length;

    final completionRate = tasks.isNotEmpty
        ? ((tasks.where((t) => t.status == TaskStatus.completed).length / tasks.length) * 100).round()
        : 0;

    // Tasks by day
    final Map<String, int> tasksByDay = {};
    for (var task in tasks) {
      final day = DateFormat('yyyy-MM-dd').format(task.deadline);
      tasksByDay[day] = (tasksByDay[day] ?? 0) + 1;
    }
    
    final overloadedDays = tasksByDay.entries
        .where((entry) => entry.value >= 3)
        .map((entry) => DateTime.parse(entry.key))
        .toList();

    // Most common effort
    final Map<EffortLevel, int> effortCounts = {};
    for (var task in tasks) {
      effortCounts[task.effort] = (effortCounts[task.effort] ?? 0) + 1;
    }
    EffortLevel? dominantEffort;
    int maxCount = 0;
    effortCounts.forEach((effort, count) {
      if (count > maxCount) {
        maxCount = count;
        dominantEffort = effort;
      }
    });

    final activeTasks = tasks.where((t) => t.status != TaskStatus.completed).length;
    final completedTasks = tasks.where((t) => t.status == TaskStatus.completed).length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Insights',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Calm feedback on your load',
                style: TextStyle(color: Color(0xFF717182)),
              ),
              const SizedBox(height: 24),

              // Current Situation
              const Text(
                'Current Situation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              if (heavyTasksIn48Hours > 0)
                _buildInsightCard(
                  icon: LucideIcons.alertCircle,
                  bgColor: const Color(0xFFFEE2E2),
                  iconColor: const Color(0xFFEF4444),
                  title: '$heavyTasksIn48Hours heavy tasks due within 48 hours',
                  description: 'Consider breaking these down into smaller chunks',
                ),

              if (overloadedDays.isNotEmpty)
                _buildInsightCard(
                  icon: LucideIcons.calendar,
                  bgColor: const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFFF59E0B),
                  title: '${DateFormat('EEEE, MMM d').format(overloadedDays.first)} is overloaded',
                  description: 'Try to redistribute tasks to lighter days',
                ),
                
              if (tasks.isNotEmpty)
                _buildInsightCard(
                  icon: LucideIcons.trendingUp,
                  bgColor: const Color(0xFFD1FAE5),
                  iconColor: const Color(0xFF10B981),
                  title: '$completionRate% completion rate',
                  description: completionRate >= 70
                      ? "You're doing great! Keep up the momentum"
                      : "Focus on completing one task at a time",
                ),
                
               _buildInsightCard(
                  icon: LucideIcons.lightbulb,
                  bgColor: const Color(0xFFE0E7FF),
                  iconColor: const Color(0xFF4F46E5),
                  title: overdueTasks > 0 
                      ? '$overdueTasks overdue tasks need attention'
                      : 'All tasks are on track',
                  description: overdueTasks > 0
                      ? 'Start with the oldest overdue task first'
                      : 'Great job staying on top of deadlines!',
                ),
                
              const SizedBox(height: 24),

              // Suggestions
              const Text(
                'Gentle Suggestions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              if (dominantEffort == EffortLevel.heavy)
                _buildSuggestionCard(
                  'Morning is your most productive time',
                  'Schedule heavy tasks for 9-11 AM',
                ),
              
              if (tasks.where((t) => t.effort == EffortLevel.heavy).length >= 3)
                _buildSuggestionCard(
                  'Break down large tasks',
                  'Heavy tasks are easier when split into 2-3 smaller ones',
                ),
                
              _buildSuggestionCard(
                'Batch similar subjects together',
                'Work on related subjects back-to-back for better focus',
              ),

              const SizedBox(height: 24),

              // Weekly Pattern
              const Text(
                'Weekly Pattern',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      _buildPatternRow('Active Tasks', '$activeTasks', const Color(0xFF1F2937)),
                      const SizedBox(height: 16),
                      _buildPatternRow('Completed This Week', '$completedTasks', const Color(0xFF10B981)),
                      const SizedBox(height: 16),
                      _buildPatternRow(
                          'Average Load', 
                          tasks.isNotEmpty ? '${(tasks.length / 7).toStringAsFixed(1)} tasks/day' : '0 tasks/day',
                          const Color(0xFF1F2937)
                      ),
                    ],
                  ),
                ),
              ),
              
              if (tasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.0),
                  child: Center(
                    child: Column(
                      children: [
                        Text('📊', style: TextStyle(fontSize: 64)),
                        SizedBox(height: 16),
                        Text('No insights yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                         Text('Add some tasks to see personalized insights', style: TextStyle(color: Color(0xFF717182))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        color: bgColor,
        elevation: 0, // React version has shadow-sm but flat look with bg color usually implies 0 elevation or low.
        // The React code `style={{ backgroundColor: insight.bgColor }}` overrides Card default bg.
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(description, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14)), // dark gray for description on colored bg
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionCard(String text, String subtext) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('💡', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(subtext, style: const TextStyle(color: Color(0xFF717182), fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatternRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF717182))),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: valueColor)),
      ],
    );
  }
}
