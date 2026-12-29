import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _focusMinutes;
  late int _shortBreakMinutes;
  late int _longBreakMinutes;

  @override
  void initState() {
    super.initState();
    final storage = StorageService.instance;
    _focusMinutes = storage.focusDuration;
    _shortBreakMinutes = storage.shortBreakDuration;
    _longBreakMinutes = storage.longBreakDuration;
  }

  Future<void> _updateDuration({
    required int value,
    required Future<void> Function(int) save,
    required void Function() update,
  }) async {
    setState(update);
    await save(value);
  }

  Future<void> _confirmResetStatistics() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset statistics?'),
        content: const Text(
          'This will reset your completed sessions and total focus time. Your tasks will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await StorageService.instance.resetStatistics();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Statistics have been reset.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 35),
      children: [
        Text(
          'Settings',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Make FocusFlow work the way you like.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 25),
        _sectionTitle(context, 'APPEARANCE'),
        Card(
          child: SwitchListTile(
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
            secondary: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            title: const Text('Dark mode'),
            subtitle: Text(
              widget.isDarkMode ? 'Dark theme is enabled' : 'Light theme is enabled',
            ),
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle(context, 'TIMER'),
        Card(
          child: Column(
            children: [
              _durationTile(
                title: 'Focus session',
                subtitle: 'Time spent working',
                value: _focusMinutes,
                onChanged: (value) => _updateDuration(
                  value: value,
                  save: StorageService.instance.setFocusDuration,
                  update: () => _focusMinutes = value,
                ),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              _durationTile(
                title: 'Short break',
                subtitle: 'A quick rest between sessions',
                value: _shortBreakMinutes,
                onChanged: (value) => _updateDuration(
                  value: value,
                  save: StorageService.instance.setShortBreakDuration,
                  update: () => _shortBreakMinutes = value,
                ),
              ),
              const Divider(height: 1, indent: 18, endIndent: 18),
              _durationTile(
                title: 'Long break',
                subtitle: 'A longer rest after focused work',
                value: _longBreakMinutes,
                onChanged: (value) => _updateDuration(
                  value: value,
                  save: StorageService.instance.setLongBreakDuration,
                  update: () => _longBreakMinutes = value,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle(context, 'DATA'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.restart_alt_rounded),
            title: const Text('Reset statistics'),
            subtitle: const Text('Clear completed sessions and focus time'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _confirmResetStatistics,
          ),
        ),
        const SizedBox(height: 22),
        _sectionTitle(context, 'ABOUT'),
        Card(
          child: Column(
            children: const [
              ListTile(
                leading: Icon(Icons.bolt_rounded),
                title: Text('FocusFlow'),
                subtitle: Text('Make time count'),
              ),
              Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                leading: Icon(Icons.privacy_tip_outlined),
                title: Text('Privacy first'),
                subtitle: Text('Your app data is stored locally on this device.'),
              ),
              Divider(height: 1, indent: 18, endIndent: 18),
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('1.0.0'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            'FOCUSFLOW  •  MAKE TIME COUNT',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
                  letterSpacing: 1.5,
                ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
      ),
    );
  }

  Widget _durationTile({
    required String title,
    required String subtitle,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 48,
            child: Text(
              '$value m',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: value < 120 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
