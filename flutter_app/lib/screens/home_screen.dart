import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:flutter_app/screens/add_task_screen.dart';
import 'package:flutter_app/widgets/load_meter.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _getMotivationalMessage() {
    const messages = [
      'Have a productive day!',
      'You\'ve got this!',
      'Make today count!',
      'Stay focused and amazing!',
      'Great things ahead!',
    ];
    return messages[DateTime.now().day % messages.length];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final weeklyStats = provider.calculateWeeklyStats();
    final upcomingTasks = provider.upcomingTasks;
    final userName = provider.userProfile.name;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Greeting Card
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text('👋', style: TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${_getTimeBasedGreeting()}${userName != null ? ', $userName' : ''}!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(LucideIcons.sparkles, color: Color(0xFFFDE047), size: 20),
                            ],
                          ),
                          Text(
                            _getMotivationalMessage(),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Weekly Load Card
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text(
                        'Weekly Load Meter',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      LoadMeter(
                        level: weeklyStats.loadLevel,
                        percentage: weeklyStats.completionRate.round(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _getComparisonIcon(weeklyStats.comparison),
                          const SizedBox(width: 8),
                          Text(
                            'This week is ${_getComparisonText(weeklyStats.comparison)}',
                            style: const TextStyle(color: Color(0xFF717182), fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          _buildStatItem('${weeklyStats.totalTaskCount}', 'Total Tasks', Colors.black),
                          _buildStatItem('${weeklyStats.heavyTaskCount}', 'Heavy Tasks', const Color(0xFFEF4444)),
                          _buildStatItem('${weeklyStats.completionRate.round()}%', 'Complete', _getLoadColor(weeklyStats.loadLevel)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Add Task Button
              SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AddTaskScreen(
                                    onSave: (task) => provider.addTask(task),
                                ),
                            ),
                        );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(LucideIcons.plus, size: 20),
                        SizedBox(width: 8),
                        Text('Add Task'),
                      ],
                    ),
                  ),
              ),
              const SizedBox(height: 24),

              // Upcoming Tasks
              const Text(
                'Upcoming Deadlines',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...upcomingTasks.take(5).map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(task.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text(
                                task.subject,
                                style: const TextStyle(color: Color(0xFF717182), fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildEffortBadge(task.effort),
                            const SizedBox(height: 4),
                            Text(
                              _formatDeadline(task.deadline),
                              style: const TextStyle(color: Color(0xFF717182), fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )),

              // Quick Stats
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4F46E5),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text('💡', style: TextStyle(fontSize: 20, color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Keep it up!', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            "You're managing your load well this week",
                            style: TextStyle(color: Color(0xFF717182), fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: color,
            ),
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

  Widget _buildEffortBadge(EffortLevel effort) {
    Color bg;
    Color fg;
    String label;

    switch (effort) {
      case EffortLevel.light:
        bg = const Color(0xFFD1FAE5); // emerald-100
        fg = const Color(0xFF047857); // emerald-700
        label = 'light';
        break;
      case EffortLevel.medium:
        bg = const Color(0xFFFEF3C7); // amber-100
        fg = const Color(0xFFB45309); // amber-700
        label = 'medium';
        break;
      case EffortLevel.heavy:
        bg = const Color(0xFFFEE2E2); // red-100
        fg = const Color(0xFFB91C1C); // red-700
        label = 'heavy';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bg),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _getComparisonIcon(String comparison) {
    switch (comparison) {
      case 'heavier':
        return const Icon(LucideIcons.trendingUp, size: 16, color: Color(0xFF717182));
      case 'lighter':
        return const Icon(LucideIcons.trendingDown, size: 16, color: Color(0xFF717182));
      default:
        return const Icon(LucideIcons.minus, size: 16, color: Color(0xFF717182));
    }
  }

  String _getComparisonText(String comparison) {
    switch (comparison) {
      case 'heavier':
        return 'heavier than last week';
      case 'lighter':
        return 'lighter than last week';
      default:
        return 'same as last week';
    }
  }

  Color _getLoadColor(LoadLevel level) {
    switch (level) {
      case LoadLevel.safe:
        return const Color(0xFF10B981);
      case LoadLevel.heavy:
        return const Color(0xFFF59E0B);
      case LoadLevel.overload:
        return const Color(0xFFEF4444);
    }
  }

  String _formatDeadline(DateTime date) {
    final now = DateTime.now();
    // final diff = date.difference(now).inDays;
    
    // Note: difference() in Dart is exact duration, might need to normalize to start of day.
    // For specific day counts like "Tomorrow", we need day comparison.
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final days = target.difference(today).inDays;

    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days < 0) return 'Overdue';
    return '$days days';
  }
}
