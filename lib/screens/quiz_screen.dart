import 'package:flutter/material.dart';
import '../services/quiz_service.dart';
import '../services/storage_service.dart'; // To get user stream
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/reference_card.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Quiz> _quizzes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await QuizService.loadQuizzes();
    final profileMap = await StorageService.loadUserProfile();
    String stream = 'Software Developer'; // Default
    if (profileMap != null) {
      final p = UserProfile.fromJson(profileMap);
      stream = p.stream;
    }
    // Get quizzes for stream or all if none specific found? Service filters by stream.
    // For demo, let's load all or just try the user's stream.
    // If empty, maybe show all for demo purposes.
    var q = QuizService.getQuizzesForStream(stream);
    if (q.isEmpty) {
      // Fallback or show empty state.
      // Let's fallback to 'Software Developer' if current stream has none, just so user sees something.
      q = QuizService.getQuizzesForStream('Software Developer');
    }

    if (mounted) {
      setState(() {
        _quizzes = q;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 24.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skill Quizzes', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                SizedBox(height: 4),
                Text("Test your knowledge and earn points", style: TextStyle(color: AppTheme.slate500)),
              ],
            ),
          ),

          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_quizzes.isEmpty)
             const Center(child: Text("No quizzes available for your stream yet."))
          else
            ..._quizzes.map((quiz) => ReferenceCard(
              onTap: () {
                // Navigate to take quiz (not fully implemented in plan, just showing list)
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Quiz taking coming soon!")));
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.indigo50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.quiz, color: AppTheme.indigo500),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(quiz.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                        Text('${quiz.questions.length} Questions', style: const TextStyle(color: AppTheme.slate500)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.slate400),
                ],
              ),
            )),
        ],
      ),
    );
  }
}
