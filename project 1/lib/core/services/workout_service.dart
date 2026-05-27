import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/workout_model.dart';
import '../models/workout_session.dart';
import '../ai/workout_generator.dart';

class WorkoutService {
  List<WorkoutModel> _workouts = [];
  final List<WorkoutSession> _sessions = [];
  static const _workoutsKey = 'microfit_workouts';
  static const _sessionsKey = 'microfit_sessions';
  static const _uuid = Uuid();

  List<WorkoutModel> get workouts => _workouts;
  List<WorkoutSession> get sessions => List.unmodifiable(_sessions);

  Future<void> initialize() async {
    _workouts = WorkoutGenerator.getDefaultWorkouts();
    final prefs = await SharedPreferences.getInstance();

    final workoutsJson = prefs.getString(_workoutsKey);
    if (workoutsJson != null) {
      final list = jsonDecode(workoutsJson) as List;
      _workouts = list.map((e) => WorkoutModel.fromJson(e)).toList();
    }

    final sessionsJson = prefs.getString(_sessionsKey);
    if (sessionsJson != null) {
      final list = jsonDecode(sessionsJson) as List;
      _sessions.addAll(list.map((e) => WorkoutSession.fromJson(e)));
    }
  }

  Future<void> _saveWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_workoutsKey, jsonEncode(_workouts.map((w) => w.toJson()).toList()));
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionsKey, jsonEncode(_sessions.map((s) => s.toJson()).toList()));
  }

  void addWorkout(WorkoutModel workout) {
    _workouts.insert(0, workout);
    _saveWorkouts();
  }

  WorkoutSession startSession(WorkoutModel workout) {
    final session = WorkoutSession(
      id: _uuid.v4(),
      workoutId: workout.id,
      startTime: DateTime.now(),
      totalExercises: workout.exercises.length,
    );
    _sessions.add(session);
    _saveSessions();
    return session;
  }

  Future<WorkoutSession> completeSession(WorkoutSession session) async {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) return session;

    final updated = session.copyWith(
      endTime: DateTime.now(),
      completed: true,
    );
    _sessions[index] = updated;
    await _saveSessions();
    return updated;
  }

  WorkoutModel generateAiWorkout({
    int durationMinutes = 3,
    String targetArea = 'Full Body',
    String difficulty = 'Medium',
    String? sorenessNote,
  }) {
    final workout = WorkoutGenerator.generateAiWorkout(
      durationMinutes: durationMinutes,
      targetArea: targetArea,
      difficulty: difficulty,
      sorenessNote: sorenessNote,
    );
    addWorkout(workout);
    return workout;
  }

  void addDefaultWorkouts() {
    _workouts = WorkoutGenerator.getDefaultWorkouts();
    _saveWorkouts();
  }

  List<WorkoutSession> getRecentSessions({int count = 10}) {
    final sorted = List<WorkoutSession>.from(_sessions)
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return sorted.take(count).toList();
  }

  int getTotalWorkouts() => _sessions.where((s) => s.completed).length;

  int getTotalMinutes() {
    return _sessions
        .where((s) => s.completed)
        .fold(0, (sum, s) => sum + s.durationSeconds) ~/ 60;
  }

  int getTotalCalories() {
    return _sessions
        .where((s) => s.completed)
        .fold(0, (sum, s) => sum + s.caloriesBurned);
  }
}
