import 'package:flutter/material.dart';
import '../services/career_service.dart';
import '../services/storage_service.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/reference_card.dart';

class CareerScreen extends StatefulWidget {
  const CareerScreen({super.key});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  UserProfile? _userProfile;
  Map<String, List<String>> _roadmap = {};
  String _dailyTip = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await CareerService.loadRoadmap();
    
    // Get daily tip safely
    try {
      _dailyTip = CareerService.getDailyTip();
    } catch (_) {
      _dailyTip = "Keep pushing forward!";
    }
    
    final profileMap = await StorageService.loadUserProfile();
    if (profileMap != null && mounted) {
      final p = UserProfile.fromJson(profileMap);
      final r = CareerService.getRoadmapForRole(p.careerGoal);
      setState(() {
        _userProfile = p;
        _roadmap = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userProfile == null) return const Center(child: CircularProgressIndicator());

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
                Text('Career Focus', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                SizedBox(height: 4),
                Text("Connect daily effort to long-term goals", style: TextStyle(color: AppTheme.slate500)),
              ],
            ),
          ),

          // Goal Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.indigo500, Colors.blue]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.track_changes, color: Colors.white),
                    SizedBox(width: 8),
                    Text("Your Goal", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.normal)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(_userProfile!.careerGoal, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                Text(_userProfile!.stream, style: TextStyle(color: AppTheme.indigo100, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Daily Reflection
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB), // amber-50
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFDE68A)), // amber-200
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.trending_up, color: Color(0xFFD97706), size: 20), // amber-600
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Daily Reflection", style: TextStyle(color: Color(0xFF78350F), fontWeight: FontWeight.bold)), // amber-900
                      const SizedBox(height: 4),
                      Text(_dailyTip, style: const TextStyle(color: Color(0xFFB45309), fontSize: 14)), // amber-700
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Roadmaps
          _buildRoadmapSection('Beginner', _roadmap['beginner'] ?? [], AppTheme.green500),
          _buildRoadmapSection('Intermediate', _roadmap['intermediate'] ?? [], AppTheme.yellow500),
          _buildRoadmapSection('Advanced', _roadmap['advanced'] ?? [], AppTheme.indigo500),

          // Motivation
          Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(top: 8, bottom: 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFAF5FF), Color(0xFFFDF2F8)]), // purple-50 to pink-50
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE9D5FF)), // purple-200
            ),
            child: Text(
              '"Every task you complete is a step toward ${_userProfile!.careerGoal}"',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.slate700, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoadmapSection(String title, List<String> steps, Color color) {
    if (steps.isEmpty) return const SizedBox();
    return ReferenceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.slate800)),
            ],
          ),
          const SizedBox(height: 16),
          ...steps.map((step) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2.0),
                  child: Icon(Icons.circle_outlined, size: 20, color: AppTheme.slate400),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(step, style: const TextStyle(color: AppTheme.slate700, fontSize: 14))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
