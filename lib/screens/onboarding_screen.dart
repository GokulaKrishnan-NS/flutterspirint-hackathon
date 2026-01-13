import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/storage_service.dart';
import '../models/user_profile.dart';

class OnboardingScreen extends StatefulWidget {
  final void Function(UserProfile) onComplete;
  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  List<String> _streams = [];
  List<String> _goals = [];
  String? _selectedStream;
  String? _selectedGoal;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final raw = await rootBundle.loadString('assets/career_data.json');
    final parsed = json.decode(raw) as Map<String, dynamic>;
    setState(() {
      _data = parsed;
      _streams = List<String>.from(parsed['streams'] as List<dynamic>);
      _selectedStream = _streams.isNotEmpty ? _streams.first : null;
      _goals = List<String>.from(parsed['goals'][_selectedStream] as List<dynamic>);
      _selectedGoal = _goals.isNotEmpty ? _goals.first : null;
    });
  }

  void _submit() async {
    if (_selectedStream == null || _selectedGoal == null) return;
    final profile = UserProfile(
      stream: _selectedStream!,
      careerGoal: _selectedGoal!,
      lastActivityDate: DateTime.now().toIso8601String(),
      onboarded: true,
    );
    await StorageService.saveUserProfile(profile.toJson());
    widget.onComplete(profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('Welcome to Career Focus', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Choose your stream and career goal to personalize your roadmap.'),
          const SizedBox(height: 16),
          if (_streams.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _selectedStream,
              items: _streams.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() {
                _selectedStream = v;
                if (_data != null && _selectedStream != null) {
                  _goals = List<String>.from(_data!['goals'][_selectedStream] as List<dynamic>);
                  _selectedGoal = _goals.isNotEmpty ? _goals.first : null;
                }
              }),
              decoration: const InputDecoration(labelText: 'Stream'),
            ),
          const SizedBox(height: 12),
          if (_goals.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _selectedGoal,
              items: _goals.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _selectedGoal = v),
              decoration: const InputDecoration(labelText: 'Career Goal'),
            ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _submit, child: const Text('Get Started'))
        ]),
      ),
    );
  }
}
