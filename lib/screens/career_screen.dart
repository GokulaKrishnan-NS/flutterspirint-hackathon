import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/storage_service.dart';

class CareerScreen extends StatefulWidget {
  const CareerScreen({super.key});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  Map<String, dynamic>? _data;
  String? _selectedStream;
  String? _selectedGoal;
  List<String> _tips = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final raw = await rootBundle.loadString('assets/career_data.json');
    final parsed = json.decode(raw) as Map<String, dynamic>;
    final s = await StorageService.loadStream();
    final g = await StorageService.loadGoal();
    setState(() {
      _data = parsed;
      _selectedStream = s ?? parsed['streams'][0] as String;
      _selectedGoal = g ?? (parsed['goals'][_selectedStream] as List).first as String;
      _updateTips();
    });
  }

  void _updateTips() {
    if (_data == null || _selectedGoal == null) return;
    final tipsMap = _data!['tips'] as Map<String, dynamic>;
    final t = tipsMap[_selectedGoal] as List<dynamic>?;
    _tips = t != null ? List<String>.from(t) : ['No tips available'];
  }

  Future<void> _saveSelection() async {
    if (_selectedStream != null) await StorageService.saveStream(_selectedStream!);
    if (_selectedGoal != null) await StorageService.saveGoal(_selectedGoal!);
  }

  @override
  Widget build(BuildContext context) {
    if (_data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final streams = List<String>.from(_data!['streams'] as List<dynamic>);
    final goalsMap = Map<String, dynamic>.from(_data!['goals'] as Map);
    final goals = List<String>.from(goalsMap[_selectedStream] as List<dynamic>);

    return Scaffold(
      appBar: AppBar(title: const Text('Career Focus')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Onboarding', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedStream,
            items: streams.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) => setState(() {
              _selectedStream = v;
              _selectedGoal = (goalsMap[_selectedStream] as List).first as String;
              _updateTips();
              _saveSelection();
            }),
            decoration: const InputDecoration(labelText: 'Stream'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedGoal,
            items: goals.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() {
              _selectedGoal = v;
              _updateTips();
              _saveSelection();
            }),
            decoration: const InputDecoration(labelText: 'Career Goal'),
          ),
          const SizedBox(height: 16),
          const Text('Roadmap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: const [Expanded(child: Text('Beginner → Intermediate → Advanced'))]),
          const Divider(),
          const Text('Daily Micro Tip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (_tips.isNotEmpty)
            Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(_tips[DateTime.now().day % _tips.length]))),
        ]),
      ),
    );
  }
}
