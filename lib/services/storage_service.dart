import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/focus_task.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late SharedPreferences _prefs;
  static const _tasksKey = 'focusflow_tasks';
  static const _sessionsKey = 'focusflow_sessions';
  static const _minutesKey = 'focusflow_minutes';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  List<FocusTask> getTasks() {
    final raw = _prefs.getString(_tasksKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => FocusTask.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<FocusTask> tasks) async {
    await _prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
  }

  int get completedSessions => _prefs.getInt(_sessionsKey) ?? 0;
  int get focusedMinutes => _prefs.getInt(_minutesKey) ?? 0;

  Future<void> addCompletedSession(int minutes) async {
    await _prefs.setInt(_sessionsKey, completedSessions + 1);
    await _prefs.setInt(_minutesKey, focusedMinutes + minutes);
  }
}
