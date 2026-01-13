import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:flutter_app/providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  final Function(String, StreamType, CareerGoal)? onComplete;

  const OnboardingScreen({super.key, this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 1;
  final _nameController = TextEditingController();
  StreamType? _selectedStream;
  CareerGoal? _selectedCareer;

  final List<Map<String, dynamic>> _streams = [
    {'value': StreamType.CSE, 'label': 'Computer Science', 'emoji': '💻'},
    {'value': StreamType.IT, 'label': 'Information Technology', 'emoji': '🌐'},
    {'value': StreamType.ECE, 'label': 'Electronics & Comm', 'emoji': '⚡'},
    {'value': StreamType.MECH, 'label': 'Mechanical Eng', 'emoji': '⚙️'},
    {'value': StreamType.CIVIL, 'label': 'Civil Engineering', 'emoji': '🏗️'},
    {'value': StreamType.OTHER, 'label': 'Other', 'emoji': '🎓'},
  ];

  final List<Map<String, dynamic>> _careers = [
    {'value': CareerGoal.penetration_tester, 'label': 'Penetration Tester', 'emoji': '🔒'},
    {'value': CareerGoal.software_developer, 'label': 'Software Developer', 'emoji': '👨‍💻'},
    {'value': CareerGoal.data_scientist, 'label': 'Data Scientist', 'emoji': '📊'},
    {'value': CareerGoal.cloud_architect, 'label': 'Cloud Architect', 'emoji': '☁️'},
    {'value': CareerGoal.devops_engineer, 'label': 'DevOps Engineer', 'emoji': '🔧'},
    {'value': CareerGoal.ml_engineer, 'label': 'ML Engineer', 'emoji': '🤖'},
  ];

  void _handleNext() {
    if (_step == 1 && _nameController.text.isNotEmpty && _selectedStream != null) {
      setState(() {
        _step = 2;
      });
    } else if (_step == 2 && _selectedCareer != null && _selectedStream != null && _nameController.text.isNotEmpty) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      provider.completeOnboarding(_nameController.text, _selectedStream!, _selectedCareer!);
      widget.onComplete?.call(_nameController.text, _selectedStream!, _selectedCareer!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEEF2FF), Color(0xFFFAF5FF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: _step == 1 ? _buildStep1() : _buildStep2(),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            const SizedBox(height: 48),
            const Text('🎯', style: TextStyle(fontSize: 64), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            const Text(
                'Welcome to Mental Load Manager',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
                "Let's personalize your experience",
                style: TextStyle(color: Color(0xFF717182), fontSize: 16),
                textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),

            Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            const Text("What's your name?", style: TextStyle(fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                    hintText: 'Enter your name',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                ),
                            ),
                            const SizedBox(height: 24),
                            const Text("Select Your Stream", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 2.5,
                                ),
                                itemCount: _streams.length,
                                itemBuilder: (context, index) {
                                    final stream = _streams[index];
                                    final isSelected = _selectedStream == stream['value'];
                                    return GestureDetector(
                                        onTap: () {
                                            setState(() {
                                                _selectedStream = stream['value'];
                                            });
                                        },
                                        child: Container(
                                            decoration: BoxDecoration(
                                                color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
                                                border: Border.all(
                                                    color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFFE5E7EB),
                                                    width: 2,
                                                ),
                                                borderRadius: BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(horizontal: 12),
                                            child: Row(
                                                children: [
                                                    Text(stream['emoji'], style: const TextStyle(fontSize: 20)),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                        child: Text(
                                                            stream['label'], 
                                                            style: TextStyle(
                                                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                                                fontSize: 12,
                                                            ),
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                    );
                                },
                            ),
                        ],
                    ),
                ),
            ),
            const SizedBox(height: 24),
            SizedBox(
                height: 48,
                child: ElevatedButton(
                    onPressed: _nameController.text.isNotEmpty && _selectedStream != null ? _handleNext : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                            Text('Continue'),
                            SizedBox(width: 8),
                            Icon(LucideIcons.arrowRight, size: 20),
                        ],
                    ),
                ),
            ),
            const SizedBox(height: 16),
            const Text('Step 1 of 2', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9CA3AF))),
        ],
      ),
    );
  }

  Widget _buildStep2() {
      return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                const SizedBox(height: 48),
                const Text('🚀', style: TextStyle(fontSize: 64), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                const Text(
                    "What's Your Career Goal?",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                    "We'll create a personalized roadmap for you",
                    style: TextStyle(color: Color(0xFF717182), fontSize: 16),
                    textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                const Text("Choose Your Path", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 12,
                                        crossAxisSpacing: 12,
                                        childAspectRatio: 2.5,
                                    ),
                                    itemCount: _careers.length,
                                    itemBuilder: (context, index) {
                                        final career = _careers[index];
                                        final isSelected = _selectedCareer == career['value'];
                                        return GestureDetector(
                                            onTap: () {
                                                setState(() {
                                                    _selectedCareer = career['value'];
                                                });
                                            },
                                            child: Container(
                                                decoration: BoxDecoration(
                                                    color: isSelected ? const Color(0xFFEEF2FF) : Colors.white,
                                                    border: Border.all(
                                                        color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFFE5E7EB),
                                                        width: 2,
                                                    ),
                                                    borderRadius: BorderRadius.circular(8),
                                                ),
                                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                                child: Row(
                                                    children: [
                                                        Text(career['emoji'], style: const TextStyle(fontSize: 20)),
                                                        const SizedBox(width: 8),
                                                        Expanded(
                                                            child: Text(
                                                                career['label'], 
                                                                style: TextStyle(
                                                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                                                    fontSize: 12,
                                                                ),
                                                            ),
                                                        ),
                                                    ],
                                                ),
                                            ),
                                        );
                                    },
                                ),
                            ],
                        ),
                    ),
                ),
                const SizedBox(height: 24),
                Row(
                    children: [
                        Expanded(
                            child: SizedBox(
                                height: 48,
                                child: OutlinedButton(
                                    onPressed: () {
                                        setState(() {
                                            _step = 1;
                                        });
                                    },
                                    style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Back'),
                                ),
                            ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                    onPressed: _selectedCareer != null ? _handleNext : null,
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF4F46E5),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                            Text('Get Started'),
                                            SizedBox(width: 8),
                                            Icon(LucideIcons.arrowRight, size: 20),
                                        ],
                                    ),
                                ),
                            ),
                        ),
                    ],
                ),
                const SizedBox(height: 16),
                const Text('Step 2 of 2', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9CA3AF))),
            ],
          ),
      );
  }
}
