import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  // DayLoad? _selectedDay; // Removed unused field

  final List<String> _weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  Color _getLoadColor(LoadLevel level) {
    switch (level) {
      case LoadLevel.safe:
        return const Color(0xFFD1FAE5);
      case LoadLevel.heavy:
        return const Color(0xFFFEF3C7);
      case LoadLevel.overload:
        return const Color(0xFFFEE2E2);
    }
  }

  double _getLoadIntensity(int taskCount) {
    if (taskCount == 0) return 0.1;
    if (taskCount == 1) return 0.4;
    if (taskCount == 2) return 0.7;
    return 1.0;
  }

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


  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final monthData = provider.monthData;
    final currentMonth = provider.currentMonth;
    final currentYear = provider.currentYear;
    final monthName = DateFormat('MMMM').format(DateTime(currentYear, currentMonth));

    // Calculate empty days padding
    // firstDayOfMonth logic was replaced by emptyCount
    // Wait, in Dart: Mon=1, Sun=7.
    // In React: getDay() -> Sun=0, Mon=1.
    // So if Dart weekday is 7 (Sun), we want 0. If 1 (Mon), we want 1.
    final emptyCount = DateTime(currentYear, currentMonth, 1).weekday == 7 
        ? 0 
        : DateTime(currentYear, currentMonth, 1).weekday;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mental Load Calendar',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Visualize your stress at a glance',
                style: TextStyle(color: Color(0xFF717182)),
              ),
              const SizedBox(height: 24),

              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Navigation
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(LucideIcons.chevronLeft),
                            onPressed: () {
                              if (currentMonth == 1) {
                                provider.setCurrentMonth(12, currentYear - 1);
                              } else {
                                provider.setCurrentMonth(currentMonth - 1, currentYear);
                              }
                            },
                          ),
                          Text(
                            '$monthName $currentYear',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.chevronRight),
                            onPressed: () {
                              if (currentMonth == 12) {
                                provider.setCurrentMonth(1, currentYear + 1);
                              } else {
                                provider.setCurrentMonth(currentMonth + 1, currentYear);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Week Days
                      Row(
                        children: _weekDays.map((day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF717182),
                              ),
                            ),
                          ),
                        )).toList(),
                      ),
                      const SizedBox(height: 8),

                      // Grid
                      GridView.custom(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        childrenDelegate: SliverChildListDelegate([
                          ...List.generate(emptyCount, (index) => const SizedBox()),
                          ...monthData.map((dayLoad) {
                            final isToday = dayLoad.date.year == DateTime.now().year &&
                                dayLoad.date.month == DateTime.now().month &&
                                dayLoad.date.day == DateTime.now().day;
                            
                            return GestureDetector(
                              onTap: () {
                                // setState(() {
                                //   _selectedDay = dayLoad;
                                // });
                                _showDayDetails(context, dayLoad);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getLoadColor(dayLoad.loadLevel).withValues(
                                      alpha: dayLoad.taskCount > 0 ? _getLoadIntensity(dayLoad.taskCount) : 0.3
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  border: isToday
                                      ? Border.all(color: const Color(0xFF4F46E5), width: 3)
                                      : Border.all(color: const Color(0xFFE5E7EB)),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Text(
                                        '${dayLoad.date.day}',
                                        style: TextStyle(
                                          fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                          color: dayLoad.taskCount > 0 ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
                                        ),
                                      ),
                                    ),
                                    if (dayLoad.taskCount > 0)
                                      Positioned(
                                        bottom: 4,
                                        right: 4, // Center logic in React was absolute bottom-1 w-5 h-5 flex center.
                                        left: 4,
                                        child: Center(
                                          child: Container(
                                            width: 20,
                                            height: 20,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF4F46E5),
                                              shape: BoxShape.circle,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              '${dayLoad.taskCount}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ]),
                      ),
                      
                      // Legend
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildLegendItem('Safe', const Color(0xFFD1FAE5)),
                          const SizedBox(width: 16),
                          _buildLegendItem('Heavy', const Color(0xFFFEF3C7)),
                          const SizedBox(width: 16),
                          _buildLegendItem('Overload', const Color(0xFFFEE2E2)),
                        ],
                      ),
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

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF717182), fontSize: 12),
        ),
      ],
    );
  }

  void _showDayDetails(BuildContext context, DayLoad dayLoad) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    DateFormat('EEEE, MMMM d').format(dayLoad.date),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: dayLoad.tasks.isNotEmpty
                        ? ListView.separated(
                            controller: scrollController,
                            itemCount: dayLoad.tasks.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final task = dayLoad.tasks[index];
                              return Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w600))),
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
                                      const SizedBox(height: 8),
                                      Text(task.subject, style: const TextStyle(color: Color(0xFF717182), fontSize: 14)),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Due: ${DateFormat('MMM d, h:mm a').format(task.deadline)}',
                                            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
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
                              );
                            },
                          )
                        : const Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('📅', style: TextStyle(fontSize: 64)),
                                SizedBox(height: 16),
                                Text(
                                  'No tasks for this day',
                                  style: TextStyle(color: Color(0xFF717182)),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
