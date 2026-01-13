import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StreakCounter extends StatelessWidget {
  final int streak;
  final int points;

  const StreakCounter({
    super.key,
    required this.streak,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Streak Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.orange500.withValues(alpha: 0.1), // orange-50
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department, color: AppTheme.orange500, size: 16),
              const SizedBox(width: 4),
              Text(
                '$streak',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.orange500.withValues(alpha: 0.9), // orange-700 equivalent
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Points Pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.indigo50,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.emoji_events, color: AppTheme.indigo500, size: 16),
              const SizedBox(width: 4),
              Text(
                '$points',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.indigo600, // indigo-700 equivalent
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
