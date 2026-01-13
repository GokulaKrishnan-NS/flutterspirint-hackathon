import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/root_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/career_screen.dart';
import 'screens/insights_screen.dart';
import 'services/storage_service.dart';
import 'models/task.dart';

void main() {
  runApp(const CareerFocusApp());
}

class CareerFocusApp extends StatelessWidget {
  const CareerFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Career Focus',
      theme: AppTheme.lightTheme,
      home: const RootScreen(),
      routes: {
        '/career': (_) => const CareerScreen(),
        '/insights': (context) => FutureBuilder<List<Task>>(
              future: StorageService.loadTasks(),
              builder: (context, snapshot) {
                final tasks = snapshot.data ?? [];
                return InsightsScreen(tasks: tasks);
              },
            ),
        '/quiz': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String? ?? 'Penetration Tester';
          return const QuizScreen();
        }
      },
    );
  }
}

