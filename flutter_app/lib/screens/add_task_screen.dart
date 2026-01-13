import 'package:flutter/material.dart';
import 'package:flutter_app/models/types.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';

class AddTaskScreen extends StatefulWidget {
  final Function(Task) onSave;

  const AddTaskScreen({super.key, required this.onSave});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  DateTime? _deadline;
  EffortLevel _effort = EffortLevel.medium;

  final List<Map<String, dynamic>> _effortOptions = [
    {'value': EffortLevel.light, 'label': 'Light', 'emoji': '🟢', 'color': const Color(0xFF10B981)},
    {'value': EffortLevel.medium, 'label': 'Medium', 'emoji': '🟡', 'color': const Color(0xFFF59E0B)},
    {'value': EffortLevel.heavy, 'label': 'Heavy', 'emoji': '🔴', 'color': const Color(0xFFEF4444)},
  ];

  void _handleSubmit() {
    if (_titleController.text.isEmpty || _subjectController.text.isEmpty || _deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Temp ID generation, logic ported from App.tsx handling
      // Actually App.tsx generates ID in handleAddTask. 
      // But here we need to pass a Task object or partial. 
      // The interface says onSave: (task: Omit<Task, 'id' | 'createdAt'>)
      // So we should construct a Task but maybe with temp ID or let Provider handle it.
      // But Dart is strong typed. Let's assume onSave takes the full Task or we define a helper class.
      // Or we just pass the full task with dummy ID/createdAt and let Provider overwrite.
      // Provider logic: handleAddTask receives Omit... then adds ID/Created.
      // I'll create the Task here but overwrite in Provider if needed, or update Provider signature.
      // Provider `addTask` takes `Task`. I'll update Provider to generate ID if I didn't already.
      // Provider code: `void addTask(Task newTask) { _tasks = [..._tasks, newTask]; }`
      // So Provider expects fully formed Task.
      // I will generate ID and createdAt here.
      title: _titleController.text,
      subject: _subjectController.text,
      deadline: _deadline!,
      effort: _effort,
      status: TaskStatus.not_started,
      createdAt: DateTime.now(),
    );

    widget.onSave(newTask);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.arrowLeft),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Add Task',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Quick 10-second entry',
                        style: TextStyle(color: Color(0xFF717182)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form in Card
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Name
                      const Text('Task Name', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Complete assignment',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Subject
                      const Text('Subject', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _subjectController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Computer Science',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Deadline
                      const Text('Deadline', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() {
                              _deadline = picked;
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(LucideIcons.calendar, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              _deadline != null
                                  ? DateFormat('EEE, MMM d, yyyy').format(_deadline!)
                                  : 'Pick a date',
                              style: TextStyle(
                                color: _deadline != null ? Colors.black : const Color(0xFF717182),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Effort Level
                      const Text('Effort Level', style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Row(
                        children: _effortOptions.map((option) {
                          final isSelected = _effort == option['value'];
                          final color = option['color'] as Color;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: GestureDetector(
                                onTap: () => setState(() => _effort = option['value']),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
                                    border: Border.all(
                                      color: isSelected ? color : Colors.grey[300]!,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(option['emoji'], style: const TextStyle(fontSize: 24)),
                                      const SizedBox(height: 4),
                                      Text(
                                        option['label'],
                                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Save Task'),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'No time picker. No complexity. Just add and go.',
                  style: TextStyle(color: Color(0xFF717182), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
