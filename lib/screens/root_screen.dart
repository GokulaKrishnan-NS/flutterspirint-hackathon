import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'tasks_screen.dart'; // Import TasksScreen
import 'career_screen.dart';
import 'insights_screen.dart';
// import 'news_screen.dart'; // Removed from main nav
import 'onboarding_screen.dart';
import 'quiz_screen.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  List<Widget> _pages = [];
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    // Updated Order: Home, Tasks, Career, Insights, Quiz
    _pages = [
      const HomeScreen(),
      const TasksScreen(),
      const CareerScreen(),
      const InsightsScreen(tasks: []), // Placeholder, loaded internally
      const QuizScreen(),
    ];
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    final m = await StorageService.loadUserProfile();
    if (m == null) {
      setState(() => _showOnboarding = true);
      return;
    }
    try {
      final p = UserProfile.fromJson(m);
      setState(() {
        _showOnboarding = !p.onboarded;
      });
    } catch (_) {
      setState(() => _showOnboarding = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return OnboardingScreen(onComplete: (profile) {
        setState(() {
          _showOnboarding = false;
        });
      });
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.mainBackgroundGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _index, children: _pages),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.slate200)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 10,
              offset: Offset(0, -2),
            )
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: SafeArea( // Handle iPhone bottom bar
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home'),
              _buildNavItem(1, Icons.check_circle_outline, Icons.check_circle, 'Tasks'), // Tasks
              _buildNavItem(2, Icons.track_changes, Icons.track_changes, 'Career'),
              _buildNavItem(3, Icons.lightbulb_outline, Icons.lightbulb, 'Insights'),
              _buildNavItem(4, Icons.quiz_outlined, Icons.quiz, 'Quiz'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _index == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _index = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: isSelected
              ? BoxDecoration(
                  color: AppTheme.indigo50,
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                size: 24,
                color: isSelected ? AppTheme.indigo600 : AppTheme.slate500,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? AppTheme.indigo600 : AppTheme.slate500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
