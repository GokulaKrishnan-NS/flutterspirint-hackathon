import 'package:flutter/material.dart';
import '../models/task.dart';

/// Simple form to add a new task. Returns Task via Navigator.pop.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  EffortLevel _effort = EffortLevel.medium;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject'),
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Text('Deadline:'),
                const SizedBox(width: 8),
                TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                          context: context,
                          initialDate: _deadline,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)));
                      if (d != null) setState(() => _deadline = d);
                    },
                    child: Text('${_deadline.year}-${_deadline.month}-${_deadline.day}'))
              ]),
              const SizedBox(height: 8),
              DropdownButtonFormField<EffortLevel>(
                initialValue: _effort,
                items: EffortLevel.values
                    .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                    .toList(),
                onChanged: (v) => setState(() => _effort = v ?? EffortLevel.medium),
                decoration: const InputDecoration(labelText: 'Effort'),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    final task = Task(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: _titleCtrl.text.trim(),
                        subject: _subjectCtrl.text.trim(),
                        deadline: _deadline,
                        effortLevel: _effort);
                    Navigator.of(context).pop(task);
                  }
                },
                child: const Text('Add Task'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
