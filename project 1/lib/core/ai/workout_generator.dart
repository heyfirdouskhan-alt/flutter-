import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/workout_model.dart';

class WorkoutGenerator {
  static const _uuid = Uuid();
  static final _random = Random();

  static final Map<String, List<ExerciseModel>> _exerciseDatabase = {
    'Full Body': [
      ExerciseModel(id: 'ex1', name: 'Jumping Jacks', description: 'Stand with feet together, jump while spreading legs and raising arms overhead.', durationSeconds: 30, bodyPart: 'Full Body', difficulty: 'Easy', formTips: ['Land softly on your toes', 'Keep your core engaged', 'Breathe rhythmically']),
      ExerciseModel(id: 'ex2', name: 'Burpees', description: 'From standing, drop into squat, kick feet back into plank, return to squat, jump up.', durationSeconds: 45, bodyPart: 'Full Body', difficulty: 'Hard', formTips: ['Land softly', 'Keep back straight during plank', 'Explode up from squat']),
      ExerciseModel(id: 'ex3', name: 'Mountain Climbers', description: 'Start in plank position, alternate driving knees toward chest.', durationSeconds: 30, bodyPart: 'Full Body', difficulty: 'Medium', formTips: ['Keep core tight', 'Don\'t let hips rise', 'Breathe steadily']),
      ExerciseModel(id: 'ex4', name: 'High Knees', description: 'Run in place while driving knees up toward chest.', durationSeconds: 30, bodyPart: 'Full Body', difficulty: 'Medium', formTips: ['Land softly', 'Pump arms', 'Keep chest up']),
    ],
    'Core': [
      ExerciseModel(id: 'ex5', name: 'Plank', description: 'Hold push-up position with body in straight line from head to heels.', durationSeconds: 45, bodyPart: 'Core', difficulty: 'Medium', formTips: ['Don\'t let hips sag', 'Pull belly button toward spine', 'Look at floor']),
      ExerciseModel(id: 'ex6', name: 'Bicycle Crunches', description: 'Lie on back, alternate bringing elbow to opposite knee in pedaling motion.', durationSeconds: 30, bodyPart: 'Core', difficulty: 'Medium', formTips: ['Don\'t pull neck', 'Twist from torso', 'Keep lower back pressed down']),
      ExerciseModel(id: 'ex7', name: 'Leg Raises', description: 'Lie flat, raise legs to 90 degrees, slowly lower without touching floor.', durationSeconds: 30, bodyPart: 'Core', difficulty: 'Hard', formTips: ['Press lower back into floor', 'Control the descent', 'Keep legs straight']),
      ExerciseModel(id: 'ex8', name: 'Russian Twists', description: 'Sit with knees bent, lean back slightly, rotate torso side to side.', durationSeconds: 30, bodyPart: 'Core', difficulty: 'Medium', formTips: ['Keep back straight', 'Twist from waist', 'Feet can hover']),
    ],
    'Upper Body': [
      ExerciseModel(id: 'ex9', name: 'Push-ups', description: 'Lower chest toward floor, keep body straight, push back up.', durationSeconds: 30, bodyPart: 'Upper Body', difficulty: 'Medium', formTips: ['Elbows at 45 degrees', 'Keep body straight', 'Full range of motion']),
      ExerciseModel(id: 'ex10', name: 'Tricep Dips', description: 'Using chair, lower body by bending elbows, push back up.', durationSeconds: 30, bodyPart: 'Upper Body', difficulty: 'Medium', formTips: ['Keep back close to chair', 'Elbows point back', 'Don\'t shrug shoulders']),
      ExerciseModel(id: 'ex11', name: 'Arm Circles', description: 'Extend arms and make small to large circles forward and backward.', durationSeconds: 20, bodyPart: 'Upper Body', difficulty: 'Easy', formTips: ['Keep arms straight', 'Move from shoulders', 'Control the motion']),
      ExerciseModel(id: 'ex12', name: 'Shoulder Taps', description: 'In plank position, alternate tapping opposite shoulder.', durationSeconds: 30, bodyPart: 'Upper Body', difficulty: 'Medium', formTips: ['Minimize hip movement', 'Keep core tight', 'Control each tap']),
    ],
    'Lower Body': [
      ExerciseModel(id: 'ex13', name: 'Bodyweight Squats', description: 'Stand feet shoulder-width, lower hips as if sitting in chair, stand back up.', durationSeconds: 30, bodyPart: 'Lower Body', difficulty: 'Easy', formTips: ['Knees track over toes', 'Keep chest up', 'Go to parallel or below']),
      ExerciseModel(id: 'ex14', name: 'Lunges', description: 'Step forward, lower both knees to 90 degrees, push back to start.', durationSeconds: 30, bodyPart: 'Lower Body', difficulty: 'Medium', formTips: ['Front knee over ankle', 'Back knee hovers', 'Keep torso upright']),
      ExerciseModel(id: 'ex15', name: 'Glute Bridges', description: 'Lie on back, knees bent, lift hips toward ceiling, squeeze glutes at top.', durationSeconds: 30, bodyPart: 'Lower Body', difficulty: 'Easy', formTips: ['Drive through heels', 'Squeeze glutes at top', 'Don\'t overextend back']),
      ExerciseModel(id: 'ex16', name: 'Calf Raises', description: 'Stand on edge of step, lower heels below step, raise up onto toes.', durationSeconds: 20, bodyPart: 'Lower Body', difficulty: 'Easy', formTips: ['Full range of motion', 'Control the movement', 'Hold at top briefly']),
    ],
    'Flexibility': [
      ExerciseModel(id: 'ex17', name: 'Forward Fold', description: 'Stand, hinge at hips, reach toward floor, relax neck and shoulders.', durationSeconds: 30, bodyPart: 'Full Body', difficulty: 'Easy', formTips: ['Bend knees if needed', 'Let head hang heavy', 'Breathe deeply']),
      ExerciseModel(id: 'ex18', name: 'Cat-Cow Stretch', description: 'On hands and knees, alternate between arching and rounding spine.', durationSeconds: 30, bodyPart: 'Core', difficulty: 'Easy', formTips: ['Move slowly', 'Sync with breath', 'Full range of motion']),
      ExerciseModel(id: 'ex19', name: 'Child\'s Pose', description: 'Kneel, sit back on heels, extend arms forward on floor, rest forehead down.', durationSeconds: 30, bodyPart: 'Full Body', difficulty: 'Easy', formTips: ['Breathe into back', 'Relax shoulders', 'Modify with knees apart']),
      ExerciseModel(id: 'ex20', name: 'Hip Flexor Stretch', description: 'Kneel on one knee, push hips forward gently, feel stretch in front of hip.', durationSeconds: 30, bodyPart: 'Lower Body', difficulty: 'Easy', formTips: ['Keep torso upright', 'Don\'t overextend', 'Breathe deeply']),
    ],
  };

  static List<WorkoutModel> getDefaultWorkouts() {
    return [
      WorkoutModel(
        id: _uuid.v4(), title: 'Quick Morning Boost', description: 'Wake up your body with this quick cardio burst.', durationMinutes: 3, difficulty: 'Easy', category: 'Cardio', caloriesBurned: 15, experienceReward: 30,
        exercises: [
          _exerciseDatabase['Full Body']![0],
          _exerciseDatabase['Full Body']![3],
          _exerciseDatabase['Flexibility']![0],
        ],
      ),
      WorkoutModel(
        id: _uuid.v4(), title: 'Desk Stretch Break', description: 'Release tension from sitting all day.', durationMinutes: 2, difficulty: 'Easy', category: 'Flexibility', caloriesBurned: 10, experienceReward: 20,
        exercises: [
          _exerciseDatabase['Flexibility']![0],
          _exerciseDatabase['Flexibility']![1],
          _exerciseDatabase['Flexibility']![2],
        ],
      ),
      WorkoutModel(
        id: _uuid.v4(), title: 'Core Crusher', description: 'Strengthen your core with these targeted exercises.', durationMinutes: 5, difficulty: 'Medium', category: 'Core', caloriesBurned: 25, experienceReward: 75,
        exercises: [
          _exerciseDatabase['Core']![0],
          _exerciseDatabase['Core']![1],
          _exerciseDatabase['Core']![2],
          _exerciseDatabase['Core']![3],
        ],
      ),
      WorkoutModel(
        id: _uuid.v4(), title: 'Upper Body Blast', description: 'Build upper body strength with bodyweight moves.', durationMinutes: 4, difficulty: 'Hard', category: 'Strength', caloriesBurned: 30, experienceReward: 100,
        exercises: [
          _exerciseDatabase['Upper Body']![0],
          _exerciseDatabase['Upper Body']![1],
          _exerciseDatabase['Upper Body']![3],
        ],
      ),
      WorkoutModel(
        id: _uuid.v4(), title: 'Quick Recovery', description: 'Gentle stretches to help your body recover.', durationMinutes: 3, difficulty: 'Easy', category: 'Flexibility', caloriesBurned: 8, experienceReward: 25,
        exercises: [
          _exerciseDatabase['Flexibility']![2],
          _exerciseDatabase['Flexibility']![3],
          _exerciseDatabase['Flexibility']![0],
        ],
      ),
      WorkoutModel(
        id: _uuid.v4(), title: 'Leg Day Express', description: 'Quick lower body workout for busy days.', durationMinutes: 4, difficulty: 'Medium', category: 'Strength', caloriesBurned: 28, experienceReward: 80,
        exercises: [
          _exerciseDatabase['Lower Body']![0],
          _exerciseDatabase['Lower Body']![1],
          _exerciseDatabase['Lower Body']![2],
        ],
      ),
    ];
  }

  static WorkoutModel generateAiWorkout({
    int durationMinutes = 3,
    String targetArea = 'Full Body',
    String difficulty = 'Medium',
    List<String> equipment = const ['None'],
    String? sorenessNote,
  }) {
    final exercises = <ExerciseModel>[];
    final availableExercises = <ExerciseModel>[];

    if (targetArea == 'Full Body') {
      _exerciseDatabase.forEach((key, value) {
        availableExercises.addAll(value);
      });
    } else if (_exerciseDatabase.containsKey(targetArea)) {
      availableExercises.addAll(_exerciseDatabase[targetArea]!);
    } else {
      availableExercises.addAll(_exerciseDatabase['Full Body']!);
    }

    final filtered = availableExercises
        .where((e) => _difficultyWeight(e.difficulty) <= _difficultyWeight(difficulty))
        .toList();

    if (filtered.isEmpty) {
      availableExercises.shuffle(_random);
      final count = _calculateExerciseCount(durationMinutes);
      for (var i = 0; i < count && i < availableExercises.length; i++) {
        exercises.add(availableExercises[i]);
      }
    } else {
      filtered.shuffle(_random);
      final count = _calculateExerciseCount(durationMinutes);
      for (var i = 0; i < count && i < filtered.length; i++) {
        exercises.add(filtered[i]);
      }
    }

    if (sorenessNote != null && sorenessNote.isNotEmpty) {
      if (sorenessNote.toLowerCase().contains('sore') || sorenessNote.toLowerCase().contains('tired')) {
        exercises.removeWhere((e) => e.difficulty == 'Hard');
        if (exercises.isEmpty) {
          exercises.addAll([_exerciseDatabase['Flexibility']![2], _exerciseDatabase['Flexibility']![0]]);
        }
      }
    }

    final totalDurationSec = exercises.fold(0, (sum, e) => sum + e.durationSeconds);
    final caloriesPerMinute = <String, int>{'Easy': 3, 'Medium': 5, 'Hard': 7};
    final estCalories = (durationMinutes * (caloriesPerMinute[difficulty] ?? 5)).clamp(5, 50);
    final expPerMinute = <String, int>{'Easy': 10, 'Medium': 20, 'Hard': 30};
    final estExp = durationMinutes * (expPerMinute[difficulty] ?? 15);

    return WorkoutModel(
      id: _uuid.v4(),
      title: '${difficulty == 'Easy' ? 'Gentle' : difficulty == 'Hard' ? 'Intense' : 'Balanced'} ${targetArea == 'Full Body' ? 'Full Body' : targetArea}',
      description: 'AI-generated ${durationMinutes}-minute $difficulty workout targeting $targetArea.',
      durationMinutes: durationMinutes,
      difficulty: difficulty,
      category: targetArea == 'Full Body' ? 'Mixed' : targetArea,
      exercises: exercises,
      isAiGenerated: true,
      caloriesBurned: estCalories,
      experienceReward: estExp,
      equipment: equipment,
    );
  }

  static int _calculateExerciseCount(int minutes) {
    if (minutes <= 1) return 2;
    if (minutes <= 3) return 3;
    if (minutes <= 5) return 4;
    return 5;
  }

  static int _difficultyWeight(String difficulty) {
    switch (difficulty) {
      case 'Easy': return 1;
      case 'Medium': return 2;
      case 'Hard': return 3;
      default: return 2;
    }
  }
}
