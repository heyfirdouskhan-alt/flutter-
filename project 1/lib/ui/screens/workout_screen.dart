import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';
import 'package:microfit_app/core/models/workout_model.dart';
import 'package:microfit_app/core/models/workout_session.dart';
import 'package:microfit_app/widgets/workout/workout_timer.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  bool _isTimerActive = false;
  bool _isWorkoutComplete = false;
  int _currentExerciseIndex = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;

  WorkoutModel? _workout;
  WorkoutSession? _session;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      if (state.activeSession != null) {
        final workouts = state.workouts;
        final session = state.activeSession!;
        final workout = workouts.firstWhere(
          (w) => w.id == session.workoutId,
          orElse: () => workouts.first,
        );
        setState(() {
          _workout = workout;
          _session = session;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _isTimerActive = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
    });
  }

  void _pauseTimer() {
    setState(() => _isTimerActive = false);
    _timer?.cancel();
  }

  void _completeWorkout() {
    _timer?.cancel();
    setState(() {
      _isWorkoutComplete = true;
      _isTimerActive = false;
    });

    if (_workout != null && _session != null) {
      final state = context.read<AppState>();
      final updatedSession = _session!.copyWith(
        durationSeconds: _elapsedSeconds,
        exercisesDone: _currentExerciseIndex + 1,
      );
      state.completeWorkout(_workout!, updatedSession);

      final streakResult = state.streakService.processWorkout(state.user, DateTime.now());
      final achievements = state.recentAchievements;

      _showCompletionDialog(streakResult.message, achievements);
    } else {
      Navigator.pop(context);
    }
  }

  void _showCompletionDialog(String streakMessage, List<String> achievements) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213e),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
              child: const Icon(Icons.check, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 20),
            const Text('Workout Complete!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text(streakMessage,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
                textAlign: TextAlign.center),
            if (achievements.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...achievements.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Color(0xFFFFD700), size: 18),
                    const SizedBox(width: 6),
                    Text('Achievement Unlocked!',
                        style: TextStyle(fontSize: 14, color: Colors.amber[300])),
                  ],
                ),
              )),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Continue'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
            ),
          ],
        ),
      ),
    );
  }

  void _nextExercise() {
    if (_workout == null) return;
    if (_currentExerciseIndex < _workout!.exercises.length - 1) {
      setState(() => _currentExerciseIndex++);
    } else {
      _completeWorkout();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_workout == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1a1a2e),
        appBar: AppBar(title: const Text('Workout')),
        body: const Center(child: Text('No active workout', style: TextStyle(color: Colors.white))),
      );
    }

    final exercise = _workout!.exercises.isNotEmpty
        ? _workout!.exercises[_currentExerciseIndex]
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: Text(_workout!.title),
        backgroundColor: const Color(0xFF16213e),
        actions: [
          IconButton(icon: const Icon(Icons.info_outline), onPressed: _showWorkoutInfo),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (exercise != null) ...[
                    Text(exercise.name,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity, height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16213e),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_getExerciseIcon(exercise.bodyPart), size: 64, color: const Color(0xFF4CAF50)),
                            const SizedBox(height: 12),
                            Text(exercise.description,
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (exercise.formTips.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a1a2e),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.tips_and_updates, color: Color(0xFF4CAF50), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(exercise.formTips[0],
                                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                  ] else
                    const Expanded(
                      child: Center(child: Text('No exercises in this workout',
                          style: TextStyle(color: Colors.white54))),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildInfoChip('Exercise', '${_currentExerciseIndex + 1}/${_workout!.exercises.length}'),
                      _buildInfoChip('Time', _formatTime(_elapsedSeconds)),
                      _buildInfoChip('Est. Cal', '${_workout!.caloriesBurned}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF16213e),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                WorkoutTimerWidget(
                  duration: exercise?.durationSeconds ?? 30,
                  isActive: _isTimerActive,
                  onTimerComplete: (_) => _nextExercise(),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildControlButton(
                      _isTimerActive ? Icons.pause : Icons.play_arrow,
                      _isTimerActive ? 'Pause' : 'Start',
                      _isTimerActive ? const Color(0xFFFF6B6B) : const Color(0xFF4CAF50),
                      _isTimerActive ? _pauseTimer : _startTimer,
                    ),
                    _buildControlButton(Icons.skip_next, 'Skip', const Color(0xFF16213e), _nextExercise, outlined: true),
                    _buildControlButton(Icons.check, 'Finish', const Color(0xFF4CAF50), _completeWorkout),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, String label, Color color, VoidCallback onPressed, {bool outlined = false}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(12),
          border: outlined ? Border.all(color: Colors.white24) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  IconData _getExerciseIcon(String bodyPart) {
    switch (bodyPart) {
      case 'Core': return Icons.fitness_center;
      case 'Upper Body': return Icons.pan_tool;
      case 'Lower Body': return Icons.directions_walk;
      case 'Full Body': return Icons.accessibility_new;
      default: return Icons.fitness_center;
    }
  }

  String _formatTime(int seconds) {
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _showWorkoutInfo() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213e),
        title: const Text('Workout Details', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Duration', '${_workout!.durationMinutes} minutes'),
            _infoRow('Difficulty', _workout!.difficulty),
            _infoRow('Category', _workout!.category),
            _infoRow('Exercises', '${_workout!.exercises.length}'),
            _infoRow('Equipment', _workout!.equipment.join(', ')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!', style: TextStyle(color: Color(0xFF4CAF50))),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
