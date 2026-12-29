import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = StorageService.instance.completedSessions;
    final minutes = StorageService.instance.focusedMinutes;
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 30),
      children: [
        Text(
          'Your progress',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text('A little progress every day adds up.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 25),
        _metric(context, 'Completed sessions', '$sessions', Icons.flag_outlined),
        const SizedBox(height: 12),
        _metric(context, 'Total focus time', '${hours}h ${remainingMinutes}m', Icons.hourglass_bottom_rounded),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Keep it consistent', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 8),
                const Text(
                  'Set a small goal, start a focus session, and build your routine one session at a time.',
                  style: TextStyle(color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: (sessions % 4) / 4,
                    minHeight: 9,
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${sessions % 4} of 4 sessions toward your next milestone',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _metric(BuildContext context, String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 15),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.grey))),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
