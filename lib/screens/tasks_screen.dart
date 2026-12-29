import 'package:flutter/material.dart';
import '../models/focus_task.dart';
import '../services/storage_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  static Future<void> showAddTask(BuildContext context) async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 70,
          decoration: const InputDecoration(hintText: 'What do you want to finish?'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text.trim()), child: const Text('Add task')),
        ],
      ),
    );
    controller.dispose();
    if (title == null || title.isEmpty) return;
    final tasks = StorageService.instance.getTasks();
    tasks.insert(0, FocusTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateTime.now(),
    ));
    await StorageService.instance.saveTasks(tasks);
  }

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<FocusTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _tasks = StorageService.instance.getTasks());

  Future<void> _toggle(FocusTask task) async {
    final updated = _tasks.map((item) => item.id == task.id ? item.copyWith(isDone: !item.isDone) : item).toList();
    await StorageService.instance.saveTasks(updated);
    _load();
  }

  Future<void> _delete(FocusTask task) async {
    final updated = _tasks.where((item) => item.id != task.id).toList();
    await StorageService.instance.saveTasks(updated);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((task) => !task.isDone).length;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 100),
        children: [
          Text('My tasks', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('$pending tasks remaining', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          if (_tasks.isEmpty)
            Card(child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
              child: Column(children: [
                Icon(Icons.task_alt, size: 48, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                const Text('Nothing on your list yet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 6),
                const Text('Add a task and make today count.', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 15),
                FilledButton.icon(onPressed: () async { await TasksScreen.showAddTask(context); _load(); }, icon: const Icon(Icons.add), label: const Text('Add your first task')),
              ]),
            ))
          else ...[
            for (final task in _tasks)
              Dismissible(
                key: ValueKey(task.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _delete(task),
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(color: Colors.red.shade700, borderRadius: BorderRadius.circular(20)),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: CheckboxListTile(
                    value: task.isDone,
                    onChanged: (_) => _toggle(task),
                    title: Text(task.title, style: TextStyle(decoration: task.isDone ? TextDecoration.lineThrough : null)),
                    subtitle: Text('Added ${task.createdAt.day}/${task.createdAt.month}/${task.createdAt.year}'),
                    controlAffinity: ListTileControlAffinity.leading,
                    secondary: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(task)),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
