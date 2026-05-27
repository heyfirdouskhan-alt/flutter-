class WorkoutModel {
  final String id;
  final String title;
  final String description;
  final int durationMinutes;
  final String difficulty;
  final String category;
  final String? imageUrl;
  final List<ExerciseModel> exercises;
  final bool isAiGenerated;
  final int caloriesBurned;
  final int experienceReward;
  final List<String> equipment;

  WorkoutModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.durationMinutes,
    this.difficulty = 'Medium',
    this.category = 'Full Body',
    this.imageUrl,
    this.exercises = const [],
    this.isAiGenerated = false,
    this.caloriesBurned = 0,
    this.experienceReward = 50,
    this.equipment = const ['None'],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'durationMinutes': durationMinutes,
    'difficulty': difficulty,
    'category': category,
    'imageUrl': imageUrl,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'isAiGenerated': isAiGenerated,
    'caloriesBurned': caloriesBurned,
    'experienceReward': experienceReward,
    'equipment': equipment,
  };

  factory WorkoutModel.fromJson(Map<String, dynamic> json) => WorkoutModel(
    id: json['id'],
    title: json['title'],
    description: json['description'] ?? '',
    durationMinutes: json['durationMinutes'] ?? 5,
    difficulty: json['difficulty'] ?? 'Medium',
    category: json['category'] ?? 'Full Body',
    imageUrl: json['imageUrl'],
    exercises: (json['exercises'] as List?)
        ?.map((e) => ExerciseModel.fromJson(e))
        .toList() ?? [],
    isAiGenerated: json['isAiGenerated'] ?? false,
    caloriesBurned: json['caloriesBurned'] ?? 0,
    experienceReward: json['experienceReward'] ?? 50,
    equipment: List<String>.from(json['equipment'] ?? ['None']),
  );
}

class ExerciseModel {
  final String id;
  final String name;
  final String description;
  final int durationSeconds;
  final int reps;
  final String? imageUrl;
  final String? videoUrl;
  final String bodyPart;
  final List<String> formTips;
  final String difficulty;

  ExerciseModel({
    required this.id,
    required this.name,
    this.description = '',
    this.durationSeconds = 30,
    this.reps = 0,
    this.imageUrl,
    this.videoUrl,
    this.bodyPart = 'Full Body',
    this.formTips = const [],
    this.difficulty = 'Medium',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'durationSeconds': durationSeconds,
    'reps': reps,
    'imageUrl': imageUrl,
    'videoUrl': videoUrl,
    'bodyPart': bodyPart,
    'formTips': formTips,
    'difficulty': difficulty,
  };

  factory ExerciseModel.fromJson(Map<String, dynamic> json) => ExerciseModel(
    id: json['id'],
    name: json['name'],
    description: json['description'] ?? '',
    durationSeconds: json['durationSeconds'] ?? 30,
    reps: json['reps'] ?? 0,
    imageUrl: json['imageUrl'],
    videoUrl: json['videoUrl'],
    bodyPart: json['bodyPart'] ?? 'Full Body',
    formTips: List<String>.from(json['formTips'] ?? []),
    difficulty: json['difficulty'] ?? 'Medium',
  );
}
