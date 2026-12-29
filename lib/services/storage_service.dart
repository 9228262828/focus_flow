import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/focus_task.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  static const String _tasksKey = 'focusflow_tasks';
  static const String _sessionsKey = 'focusflow_sessions';
  static const String _minutesKey = 'focusflow_minutes';
  static const String _darkModeKey = 'focusflow_dark_mode';
  static const String _focusDurationKey = 'focusflow_focus_duration';
  static const String _shortBreakKey = 'focusflow_short_break';
  static const String _longBreakKey = 'focusflow_long_break';

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _storage {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('StorageService.init() must be called before runApp().');
    }
    return prefs;
  }

  List<FocusTask> getTasks() {
    final raw = _storage.getString(_tasksKey);
    if (raw == null || raw.isEmpty) return <FocusTask>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <FocusTask>[];
      return decoded
          .whereType<Map>()
          .map((item) => FocusTask.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return <FocusTask>[];
    }
  }

  Future<void> saveTasks(List<FocusTask> tasks) async {
    await _storage.setString(
      _tasksKey,
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
  }

  int get completedSessions => _storage.getInt(_sessionsKey) ?? 0;
  int get focusedMinutes => _storage.getInt(_minutesKey) ?? 0;

  Future<void> addCompletedSession(int minutes) async {
    await _storage.setInt(_sessionsKey, completedSessions + 1);
    await _storage.setInt(_minutesKey, focusedMinutes + minutes);
  }

  bool get isDarkMode => _storage.getBool(_darkModeKey) ?? true;

  Future<void> setDarkMode(bool value) async {
    await _storage.setBool(_darkModeKey, value);
  }

  int get focusDuration => _storage.getInt(_focusDurationKey) ?? 25;
  int get shortBreakDuration => _storage.getInt(_shortBreakKey) ?? 5;
  int get longBreakDuration => _storage.getInt(_longBreakKey) ?? 15;

  Future<void> setFocusDuration(int value) =>
      _storage.setInt(_focusDurationKey, value);

  Future<void> setShortBreakDuration(int value) =>
      _storage.setInt(_shortBreakKey, value);

  Future<void> setLongBreakDuration(int value) =>
      _storage.setInt(_longBreakKey, value);

  Future<void> resetStatistics() async {
    await _storage.setInt(_sessionsKey, 0);
    await _storage.setInt(_minutesKey, 0);
  }
}
