import 'package:flutter/material.dart';

import '../models/focus_task.dart';
import '../services/storage_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  late List<FocusTask> _tasks;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tasks = StorageService.instance.getTasks();
  }

  Future<void> _showAddTaskDialog() async {
    if (_isSaving) return;
    final controller = TextEditingController();
    String? title;

    try {
      title = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('New task'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 70,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What do you want to finish?',
              counterText: '',
            ),
            onSubmitted: (value) =>
                Navigator.of(dialogContext).pop(value.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text('Add task'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }

    if (!mounted || title == null || title.trim().isEmpty) return;

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final updatedTasks = [
      FocusTask(
        id: now.microsecondsSinceEpoch.toString(),
        title: title.trim(),
        createdAt: now,
      ),
      ..._tasks,
    ];

    try {
      await StorageService.instance.saveTasks(updatedTasks);
      if (!mounted) return;
      setState(() {
        _tasks = updatedTasks;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this task. Please try again.')),
      );
    }
  }

  Future<void> _toggleTask(FocusTask task) async {
    final updated = _tasks
        .map((item) => item.id == task.id
            ? item.copyWith(isDone: !item.isDone)
            : item)
        .toList();
    setState(() => _tasks = updated);
    await StorageService.instance.saveTasks(updated);
  }

  Future<void> _deleteTask(FocusTask task) async {
    final updated = _tasks.where((item) => item.id != task.id).toList();
    setState(() => _tasks = updated);
    await StorageService.instance.saveTasks(updated);
  }

  @override
  Widget build(BuildContext context) {
    final pending = _tasks.where((task) => !task.isDone).length;
    final completed = _tasks.length - pending;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 100),
      children: [
        Text(
          'My tasks',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          '$pending tasks remaining · $completed completed',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        if (_tasks.isEmpty)
          _emptyState()
        else
          ..._tasks.map(_taskTile),
      ],
    );
  }

  Widget _emptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
        child: Column(
          children: [
            Icon(Icons.task_alt, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            const Text(
              'Nothing on your list yet',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add a task and make today count.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            FilledButton.icon(
              onPressed: _isSaving ? null : _showAddTaskDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add your first task'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskTile(FocusTask task) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteTask(task),
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: CheckboxListTile(
          value: task.isDone,
          onChanged: (_) => _toggleTask(task),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              color: task.isDone ? Colors.grey : null,
            ),
          ),
          subtitle: Text(
            'Added ${task.createdAt.day}/${task.createdAt.month}/${task.createdAt.year}',
          ),
          controlAffinity: ListTileControlAffinity.leading,
          secondary: IconButton(
            tooltip: 'Delete task',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _deleteTask(task),
          ),
        ),
      ),
    );
  }
}
