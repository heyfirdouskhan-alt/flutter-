class WorkoutSession {
  final String id;
  final String workoutId;
  final DateTime startTime;
  final DateTime? endTime;
  final bool completed;
  final int exercisesDone;
  final int totalExercises;
  final int durationSeconds;
  final int caloriesBurned;
  final int experienceGained;
  final Map<String, int> exerciseReps;
  final double averageFormScore;

  WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.startTime,
    this.endTime,
    this.completed = false,
    this.exercisesDone = 0,
    this.totalExercises = 0,
    this.durationSeconds = 0,
    this.caloriesBurned = 0,
    this.experienceGained = 0,
    this.exerciseReps = const {},
    this.averageFormScore = 0.0,
  });

  Duration get duration => Duration(seconds: durationSeconds);
  String get formattedDuration {
    final min = durationSeconds ~/ 60;
    final sec = durationSeconds % 60;
    return '${min}m ${sec}s';
  }

  WorkoutSession copyWith({
    String? id,
    String? workoutId,
    DateTime? startTime,
    DateTime? endTime,
    bool? completed,
    int? exercisesDone,
    int? totalExercises,
    int? durationSeconds,
    int? caloriesBurned,
    int? experienceGained,
    Map<String, int>? exerciseReps,
    double? averageFormScore,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      completed: completed ?? this.completed,
      exercisesDone: exercisesDone ?? this.exercisesDone,
      totalExercises: totalExercises ?? this.totalExercises,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      experienceGained: experienceGained ?? this.experienceGained,
      exerciseReps: exerciseReps ?? this.exerciseReps,
      averageFormScore: averageFormScore ?? this.averageFormScore,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'workoutId': workoutId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'completed': completed,
    'exercisesDone': exercisesDone,
    'totalExercises': totalExercises,
    'durationSeconds': durationSeconds,
    'caloriesBurned': caloriesBurned,
    'experienceGained': experienceGained,
    'exerciseReps': exerciseReps,
    'averageFormScore': averageFormScore,
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> json) => WorkoutSession(
    id: json['id'],
    workoutId: json['workoutId'],
    startTime: DateTime.parse(json['startTime']),
    endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
    completed: json['completed'] ?? false,
    exercisesDone: json['exercisesDone'] ?? 0,
    totalExercises: json['totalExercises'] ?? 0,
    durationSeconds: json['durationSeconds'] ?? 0,
    caloriesBurned: json['caloriesBurned'] ?? 0,
    experienceGained: json['experienceGained'] ?? 0,
    exerciseReps: Map<String, int>.from(json['exerciseReps'] ?? {}),
    averageFormScore: (json['averageFormScore'] ?? 0.0).toDouble(),
  );
}
