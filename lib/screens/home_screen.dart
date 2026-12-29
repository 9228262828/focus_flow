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
  static const int _focusSeconds = 25 * 60;
  FocusMode _mode = FocusMode.focus;
  int _remaining = _focusSeconds;
  Timer? _timer;
  bool _running = false;

  int get _duration => switch (_mode) {
        FocusMode.focus => 25 * 60,
        FocusMode.shortBreak => 5 * 60,
        FocusMode.longBreak => 15 * 60,
      };

  String get _modeLabel => switch (_mode) {
        FocusMode.focus => 'Focus session',
        FocusMode.shortBreak => 'Short break',
        FocusMode.longBreak => 'Long break',
      };

  String get _formatted {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _selectMode(FocusMode mode) {
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _remaining = _duration;
      _running = false;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remaining <= 1) {
        timer.cancel();
        if (_mode == FocusMode.focus) {
          await StorageService.instance.addCompletedSession(25);
        }
        if (!mounted) return;
        setState(() {
          _remaining = 0;
          _running = false;
        });
        _showFinished();
      } else {
        if (mounted) setState(() => _remaining--);
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _duration;
      _running = false;
    });
  }

  void _showFinished() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_mode == FocusMode.focus ? 'Great work! Session completed.' : 'Break completed.')),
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)),
              child: Icon(Icons.bolt_rounded, color: Theme.of(context).colorScheme.primary, size: 25),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('FOCUSFLOW', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
              SizedBox(height: 3),
              Text('Make time count', style: TextStyle(color: Colors.grey)),
            ])),
            IconButton(onPressed: () => _showSettings(context), icon: const Icon(Icons.tune_rounded)),
          ],
        ),
        const SizedBox(height: 34),
        Text('Ready to focus?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 22),
        Center(child: TimerRing(progress: _remaining / _duration, time: _formatted, label: _modeLabel)),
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
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.refresh), label: const Text('Reset')),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _toggleTimer,
            icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
            label: Text(_running ? 'Pause' : 'Start focus'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15)),
          ),
        ]),
        const SizedBox(height: 30),
        Row(children: [
          Expanded(child: _statCard('Sessions', '$sessions', Icons.check_circle_outline)),
          const SizedBox(width: 12),
          Expanded(child: _statCard('Focus time', '${StorageService.instance.focusedMinutes} min', Icons.schedule)),
        ]),
        const SizedBox(height: 18),
        Card(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.task_alt)),
          title: const Text('Plan your next step', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Keep your tasks clear and simple.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: widget.onOpenTasks,
        )),
      ],
    );
  }

  Widget _modeChip(String label, FocusMode mode) {
    final selected = _mode == mode;
    return ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => _selectMode(mode));
  }

  Widget _statCard(String title, String value, IconData icon) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 14),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
      ]),
    ),
  );

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => const Padding(
        padding: EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('FocusFlow settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text('Default sessions: 25 minutes'),
          Text('Short break: 5 minutes'),
          Text('Long break: 15 minutes'),
          SizedBox(height: 20),
        ]),
      ),
    );
  }
}
