import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:flutter_app/utils/mock_data.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

class CareerScreen extends StatefulWidget {
  const CareerScreen({super.key});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  String? _expandedStepId;

  Color _getLevelBgColor(CareerLevel level) {
    switch (level) {
      case CareerLevel.beginner: return const Color(0xFFD1FAE5);
      case CareerLevel.intermediate: return const Color(0xFFFEF3C7);
      case CareerLevel.advanced: return const Color(0xFFE0E7FF);
    }
  }

  Color _getLevelTextColor(CareerLevel level) {
    switch (level) {
      case CareerLevel.beginner: return const Color(0xFF065F46);
      case CareerLevel.intermediate: return const Color(0xFF92400E);
      case CareerLevel.advanced: return const Color(0xFF3730A3);
    }
  }

  Color _getLevelBorderColor(CareerLevel level) {
    switch (level) {
      case CareerLevel.beginner: return const Color(0xFF10B981);
      case CareerLevel.intermediate: return const Color(0xFFF59E0B);
      case CareerLevel.advanced: return const Color(0xFF4F46E5);
    }
  }

  double _calculateProgress(CareerStep step) {
    if (step.checklist.isEmpty) return 0.0;
    final completed = step.checklist.where((i) => i.completed).length;
    return completed / step.checklist.length;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final userProfile = provider.userProfile;
    final careerSteps = provider.careerSteps;
    // achievements are global mock data, not in provider state explicitly but accessible.
    // In real app, achievements might be calculated or stored. 
    // MockData exports mockAchievements. We should filter unlocked ones based on some criteria, 
    // but the React code uses `achievements.filter(a => a.unlockedAt)`. 
    // `mockAchievements` in React has `unlockedAt` hardcoded for some.
    // So distinct user state for achievements isn't implemented in the provider logic yet 
    // (other than what's hardcoded in mock data).
    // I'll import mockAchievements from utils.
    // Provider doesn't manage achievements list state. I'll just use the mock list filtered by unlockedAt.
    // Note: The prompt says "without loss of functionality". React logic uses `mockAchievements` directly.
    // I'll assume they are static for now or effectively static.
        
    final overallProgress = careerSteps.isNotEmpty
        ? careerSteps.fold(0.0, (acc, step) => acc + _calculateProgress(step)) / careerSteps.length
        : 0.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Career Focus',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                'Your path to ${userProfile.careerGoal?.name.replaceAll('_', ' ').toUpperCase() ?? 'SUCCESS'}',
                style: const TextStyle(color: Color(0xFF717182)),
              ),
              const SizedBox(height: 24),

              // Gamification Stats
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                        _buildStat('Day Streak', '${userProfile.streak}', LucideIcons.flame),
                        _buildStat('Points', '${userProfile.points}', LucideIcons.star),
                        _buildStat('Achievements', '${mockAchievements.where((a) => a.unlockedAt != null).length}', LucideIcons.trophy),
                    ],
                ),
              ),
              const SizedBox(height: 24),

              // Overall Progress
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                                const Text('Overall Progress', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                Text('${(overallProgress * 100).round()}%', style: const TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.bold)),
                            ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                                value: overallProgress,
                                minHeight: 12,
                                backgroundColor: const Color(0xFFF3F4F6),
                                color: const Color(0xFF4F46E5),
                            ),
                        ),
                        const SizedBox(height: 12),
                        const Text('Keep going! Every small step counts towards your goal.', style: TextStyle(color: Color(0xFF717182), fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Career Roadmap
              const Text('Career Roadmap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: careerSteps.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                      final step = careerSteps[index];
                      final isExpanded = _expandedStepId == step.id;
                      final progress = _calculateProgress(step);
                      
                      return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border(left: BorderSide(color: _getLevelBorderColor(step.level), width: 4)),
                              boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                  ),
                              ],
                          ),
                          child: Column(
                              children: [
                                  InkWell(
                                      onTap: () {
                                          setState(() {
                                              _expandedStepId = isExpanded ? null : step.id;
                                          });
                                      },
                                      borderRadius: isExpanded 
                                          ? const BorderRadius.vertical(top: Radius.circular(12)) 
                                          : BorderRadius.circular(12),
                                      child: Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                  Row(
                                                      children: [
                                                          Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                              decoration: BoxDecoration(
                                                                  color: _getLevelBgColor(step.level),
                                                                  borderRadius: BorderRadius.circular(12),
                                                              ),
                                                              child: Text(
                                                                  step.level.name,
                                                                  style: TextStyle(
                                                                      color: _getLevelTextColor(step.level),
                                                                      fontSize: 12,
                                                                      fontWeight: FontWeight.w500,
                                                                  ),
                                                              ),
                                                          ),
                                                          const SizedBox(width: 8),
                                                          if (step.completed)
                                                              const Icon(LucideIcons.checkCircle2, size: 16, color: Color(0xFF16A34A)),
                                                          const Spacer(),
                                                          Text(step.estimatedTime, style: const TextStyle(color: Color(0xFF717182), fontSize: 12)),
                                                      ],
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(step.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                                                  const SizedBox(height: 4),
                                                  Text(step.description, style: const TextStyle(color: Color(0xFF717182), fontSize: 14)),
                                                  const SizedBox(height: 12),
                                                  ClipRRect(
                                                      borderRadius: BorderRadius.circular(4),
                                                      child: LinearProgressIndicator(
                                                          value: progress,
                                                          minHeight: 8,
                                                          backgroundColor: const Color(0xFFF3F4F6),
                                                          color: const Color(0xFF4F46E5),
                                                      ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                      '${step.checklist.where((i) => i.completed).length} of ${step.checklist.length} completed',
                                                      style: const TextStyle(color: Color(0xFF717182), fontSize: 12),
                                                  ),
                                              ],
                                          ),
                                      ),
                                  ),
                                  if (isExpanded)
                                      Container(
                                          decoration: const BoxDecoration(
                                              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
                                          ),
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                              children: step.checklist.map((item) => Padding(
                                                  padding: const EdgeInsets.only(bottom: 8.0),
                                                  child: InkWell(
                                                      onTap: () {
                                                          provider.toggleChecklistItem(step.id, item.id);
                                                      },
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: Padding(
                                                          padding: const EdgeInsets.all(8.0),
                                                          child: Row(
                                                              children: [
                                                                  Icon(
                                                                      item.completed ? LucideIcons.checkCircle2 : LucideIcons.circle,
                                                                      color: item.completed ? const Color(0xFF16A34A) : const Color(0xFF9CA3AF),
                                                                      size: 20,
                                                                  ),
                                                                  const SizedBox(width: 12),
                                                                  Expanded(
                                                                      child: Text(
                                                                          item.task,
                                                                          style: TextStyle(
                                                                              decoration: item.completed ? TextDecoration.lineThrough : null,
                                                                              color: item.completed ? const Color(0xFF9CA3AF) : null,
                                                                          ),
                                                                      ),
                                                                  ),
                                                              ],
                                                          ),
                                                      ),
                                                  ),
                                              )).toList(),
                                          ),
                                      ),
                              ],
                          ),
                      );
                  },
              ),
              const SizedBox(height: 24),
              
              const Text('Achievements', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.9,
                  ),
                  itemCount: mockAchievements.length,
                  itemBuilder: (context, index) {
                      final achievement = mockAchievements[index];
                      final isUnlocked = achievement.unlockedAt != null;
                      return Card(
                          color: isUnlocked ? const Color(0xFFF0F9FF) : Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Opacity(
                              opacity: isUnlocked ? 1.0 : 0.5,
                              child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                          Text(achievement.icon, style: const TextStyle(fontSize: 32)),
                                          const SizedBox(height: 8),
                                          Text(achievement.title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                          const SizedBox(height: 4),
                                          Text(achievement.description, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF717182), fontSize: 11)),
                                          if (isUnlocked) ...[
                                              const SizedBox(height: 8),
                                              Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                      color: const Color(0xFFD1FAE5),
                                                      borderRadius: BorderRadius.circular(12),
                                                      border: Border.all(color: const Color(0xFF10B981)),
                                                  ),
                                                  child: const Text('Unlocked', style: TextStyle(color: Color(0xFF065F46), fontSize: 10, fontWeight: FontWeight.bold)),
                                              ),
                                          ],
                                      ],
                                  ),
                              ),
                          ),
                      );
                  },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
      ],
    );
  }
}
