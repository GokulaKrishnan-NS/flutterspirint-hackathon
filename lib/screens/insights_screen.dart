import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/insight_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/reference_card.dart';

class InsightsScreen extends StatelessWidget {
  final List<Task> tasks;

  const InsightsScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final insights = InsightEngine.generateInsights(tasks);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.only(bottom: 24.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cognitive Load Insights', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                SizedBox(height: 4),
                Text("AI-powered analysis of your workload", style: TextStyle(color: AppTheme.slate500)),
              ],
            ),
          ),

          // Alerts
          ...insights.map((alert) {
             Color bgColor;
             Color borderColor;
             Color titleColor;
             Color descColor;
             IconData icon;
             Color iconColor;

             switch (alert.type) {
               case 'red':
                 bgColor = const Color(0xFFFEF2F2); // red-50
                 borderColor = const Color(0xFFFECACA); // red-200
                 titleColor = const Color(0xFF991B1B); // red-800
                 descColor = const Color(0xFFB91C1C); // red-700
                 icon = Icons.warning_amber_rounded;
                 iconColor = const Color(0xFFDC2626); // red-600
                 break;
               case 'orange':
                 bgColor = const Color(0xFFFFF7ED); // orange-50
                 borderColor = const Color(0xFFFFE4E6); // orange-200 (approx)
                 titleColor = const Color(0xFF9A3412); // orange-800
                 descColor = const Color(0xFFC2410C); // orange-700
                 icon = Icons.priority_high;
                 iconColor = const Color(0xFFEA580C); // orange-600
                 break;
               case 'green':
                 bgColor = const Color(0xFFF0FDF4); // green-50
                 borderColor = const Color(0xFFBBF7D0); // green-200
                 titleColor = const Color(0xFF166534); // green-800
                 descColor = const Color(0xFF15803D); // green-700
                 icon = Icons.check_circle_outline;
                 iconColor = const Color(0xFF16A34A); // green-600
                 break;
               default: // blue
                 bgColor = const Color(0xFFEFF6FF); // blue-50
                 borderColor = const Color(0xFFBFDBFE); // blue-200
                 titleColor = const Color(0xFF1E40AF); // blue-800
                 descColor = const Color(0xFF1D4ED8); // blue-700
                 icon = Icons.info_outline;
                 iconColor = const Color(0xFF2563EB); // blue-600
             }

             return Container(
               margin: const EdgeInsets.only(bottom: 16),
               padding: const EdgeInsets.all(16),
               decoration: BoxDecoration(
                 color: bgColor,
                 border: Border.all(color: borderColor),
                 borderRadius: BorderRadius.circular(12),
               ),
               child: Row(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Icon(icon, color: iconColor, size: 24),
                   const SizedBox(width: 12),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(alert.title, style: TextStyle(color: titleColor, fontWeight: FontWeight.bold, fontSize: 16)),
                         const SizedBox(height: 4),
                         Text(alert.description, style: TextStyle(color: descColor, fontSize: 14)),
                       ],
                     ),
                   ),
                 ],
               ),
             );
          }),

          // Stats Summary
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 24),
            ReferenceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text("Quick Stats", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                   const SizedBox(height: 16),
                   GridView.count(
                     crossAxisCount: 2,
                     shrinkWrap: true,
                     physics: const NeverScrollableScrollPhysics(),
                     mainAxisSpacing: 12,
                     crossAxisSpacing: 12,
                     childAspectRatio: 1.5,
                     children: [
                       _buildStatItem('${tasks.length}', 'Total Tasks'),
                       _buildStatItem('${tasks.where((t) => t.status == TaskStatus.completed).length}', 'Completed'),
                       _buildStatItem('${tasks.where((t) => t.status != TaskStatus.completed).length}', 'In Progress'),
                       _buildStatItem('${(tasks.where((t) => t.status == TaskStatus.completed).length / tasks.length * 100).round()}%', 'Completion'),
                     ],
                   )
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.slate50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.slate500)),
        ],
      ),
    );
  }
}
