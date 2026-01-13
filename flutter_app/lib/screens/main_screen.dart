import 'package:flutter/material.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/calendar_screen.dart';
import 'package:flutter_app/screens/task_list_screen.dart';
import 'package:flutter_app/screens/insights_screen.dart';
import 'package:flutter_app/screens/career_screen.dart';
import 'package:flutter_app/screens/onboarding_screen.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CalendarScreen(),
    const TaskListScreen(),
    const InsightsScreen(),
    const CareerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    if (!provider.userProfile.onboardingCompleted) {
      return OnboardingScreen(
        onComplete: (name, stream, careerGoal) {
           provider.completeOnboarding(name, stream, careerGoal);
        },
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.calendar),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.listTodo),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.barChart2),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.graduationCap),
            label: 'Career',
          ),
        ],
      ),
    );
  }
}
