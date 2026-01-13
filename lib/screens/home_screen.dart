import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/storage_service.dart';
import '../services/load_service.dart';
import '../widgets/task_tile.dart';
import '../widgets/heat_row.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await StorageService.loadTasks();
    setState(() => _tasks = loaded);
  }

  Future<void> _save() async {
    await StorageService.saveTasks(_tasks);
  }

  void _addTask() async {
    final result = await Navigator.of(context).push<Task>(MaterialPageRoute(builder: (_) => const AddTaskScreen()));
    if (result != null) {
      setState(() => _tasks.add(result));
      await _save();
    }
  }

  void _startTask(Task t) async {
    setState(() {
      t.status = TaskStatus.inProgress;
    });
    await _save();
  }

  void _completeTask(Task t) async {
    setState(() {
      t.status = TaskStatus.completed;
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final daily = LoadService.dailyLoad(_tasks);
    final weekStart = DateTime.now();
    final weekly = LoadService.weeklyScore(daily, DateTime(weekStart.year, weekStart.month, weekStart.day));
    final statusColor = LoadService.weeklyStatusColor(weekly);

    return Scaffold(
      appBar: AppBar(title: const Text('Career Focus')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text('This Week'),
                subtitle: Text('Load: $weekly'),
                trailing: CircleAvatar(backgroundColor: statusColor),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('Upcoming (heat)')),
                  ...daily.entries.take(7).map((e) {
                    final day = e.key;
                    final load = e.value;
                    final color = LoadService.weeklyStatusColor(load);
                    return HeatRow(label: '${day.month}/${day.day}', load: load, color: color);
                  }),
                  const Divider(),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('Tasks')),
                  ..._tasks.map((t) => TaskTile(
                        task: t,
                        onStart: () => _startTask(t),
                        onComplete: () => _completeTask(t),
                      ))
                ],
              ),
            )
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        child: const Icon(Icons.add),
      ),
      drawer: Drawer(
        child: ListView(children: [
          const DrawerHeader(child: Text('Career Focus')),
          ListTile(
            title: const Text('Insights'),
            onTap: () => Navigator.of(context).pushNamed('/insights'),
          ),
          ListTile(
            title: const Text('Career'),
            onTap: () => Navigator.of(context).pushNamed('/career'),
          )
        ]),
      ),
    );
  }
}
