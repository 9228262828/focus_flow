import 'dart:async';

import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../widgets/timer_ring.dart';

enum FocusMode { focus, shortBreak, longBreak }

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenTasks;

  const HomeScreen({super.key, required this.onOpenTasks});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FocusMode _mode = FocusMode.focus;
  int _remainingSeconds = 25 * 60;
  Timer? _timer;
  bool _isRunning = false;

  int get _durationSeconds {
    final storage = StorageService.instance;
    switch (_mode) {
      case FocusMode.focus:
        return storage.focusDuration * 60;
      case FocusMode.shortBreak:
        return storage.shortBreakDuration * 60;
      case FocusMode.longBreak:
        return storage.longBreakDuration * 60;
    }
  }

  String get _modeLabel {
    switch (_mode) {
      case FocusMode.focus:
        return 'Focus session';
      case FocusMode.shortBreak:
        return 'Short break';
      case FocusMode.longBreak:
        return 'Long break';
    }
  }

  String get _formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _durationSeconds;
  }

  void _selectMode(FocusMode mode) {
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _remainingSeconds = _durationSecondsFor(mode);
      _isRunning = false;
    });
  }

  int _durationSecondsFor(FocusMode mode) {
    final storage = StorageService.instance;
    switch (mode) {
      case FocusMode.focus:
        return storage.focusDuration * 60;
      case FocusMode.shortBreak:
        return storage.shortBreakDuration * 60;
      case FocusMode.longBreak:
        return storage.longBreakDuration * 60;
    }
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    if (_remainingSeconds <= 0) {
      setState(() => _remainingSeconds = _durationSeconds);
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds <= 1) {
        timer.cancel();
        if (_mode == FocusMode.focus) {
          await StorageService.instance.addCompletedSession(
            StorageService.instance.focusDuration,
          );
        }
        if (!mounted) return;
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
        _showFinishedMessage();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _durationSeconds;
      _isRunning = false;
    });
  }

  void _showFinishedMessage() {
    final message = _mode == FocusMode.focus
        ? 'Great work! Focus session completed.'
        : 'Break completed.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = StorageService.instance.completedSessions;
    final focusedMinutes = StorageService.instance.focusedMinutes;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.bolt_rounded, color: Theme.of(context).colorScheme.primary, size: 25),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FOCUSFLOW', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
                  SizedBox(height: 3),
                  Text('Make time count', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 34),
        Text(
          'Ready to focus?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 22),
        Center(
          child: TimerRing(
            progress: _durationSeconds == 0 ? 0 : _remainingSeconds / _durationSeconds,
            time: _formattedTime,
            label: _modeLabel,
          ),
        ),
        const SizedBox(height: 25),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            _modeChip('Focus', FocusMode.focus),
            _modeChip('Short break', FocusMode.shortBreak),
            _modeChip('Long break', FocusMode.longBreak),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _resetTimer,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: _toggleTimer,
              icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
              label: Text(_isRunning ? 'Pause' : 'Start focus'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(child: _statCard('Sessions', '$sessions', Icons.check_circle_outline)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('Focus time', '$focusedMinutes min', Icons.schedule)),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.task_alt)),
            title: const Text('Plan your next step', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Keep your tasks clear and simple.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: widget.onOpenTasks,
          ),
        ),
      ],
    );
  }

  Widget _modeChip(String label, FocusMode mode) {
    return ChoiceChip(
      label: Text(label),
      selected: _mode == mode,
      onSelected: (_) => _selectMode(mode),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
