import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../models/workout_session.dart';
import '../models/battle_model.dart';
import '../ai/workout_concierge.dart';
import '../ai/pose_estimator.dart';
import '../gamification/streak_system.dart';
import '../gamification/achievement_system.dart';
import '../services/auth_service.dart';
import '../services/workout_service.dart';
import '../services/streak_service.dart';
import '../services/battle_service.dart';

class AppState extends ChangeNotifier {
  final AuthService authService;
  final WorkoutService workoutService;
  final StreakService streakService;
  final BattleService battleService;
  final WorkoutConcierge concierge;

  UserModel get user => authService.currentUser!;
  List<WorkoutModel> get workouts => workoutService.workouts;
  List<WorkoutSession> get sessions => workoutService.sessions;
  BossModel? get currentBoss => battleService.currentBoss;
  List<QuestModel> get quests => battleService.quests;

  WorkoutSession? _activeSession;
  WorkoutSession? get activeSession => _activeSession;

  PoseEstimationResult? _lastPoseResult;
  PoseEstimationResult? get lastPoseResult => _lastPoseResult;

  List<String> _recentAchievements = [];
  List<String> get recentAchievements => _recentAchievements;

  AppState({
    required this.authService,
    required this.workoutService,
    required this.streakService,
    required this.battleService,
    required this.concierge,
  });

  Future<void> initialize() async {
    await authService.initialize();
    await workoutService.initialize();
    battleService.initialize();
    notifyListeners();
  }

  Future<void> completeWorkout(WorkoutModel workout, WorkoutSession session) async {
    final completedSession = await workoutService.completeSession(session);

    final now = DateTime.now();
    final streakResult = streakService.processWorkout(user, now);

    var updatedUser = user.copyWith(
      totalWorkouts: user.totalWorkouts + 1,
      totalMinutes: user.totalMinutes + workout.durationMinutes,
      totalCalories: user.totalCalories + workout.caloriesBurned,
      currentStreak: streakResult.newStreak,
      longestStreak: streakResult.newLongestStreak ?? user.longestStreak,
      lastWorkoutDate: now,
      experience: user.experience + (workout.experienceReward * streakResult.multiplier).round(),
    );

    while (updatedUser.experience >= updatedUser.nextLevelExp) {
      updatedUser = updatedUser.copyWith(
        level: updatedUser.level + 1,
        experience: updatedUser.experience - updatedUser.nextLevelExp,
        nextLevelExp: (updatedUser.nextLevelExp * 1.2).round(),
      );
    }

    final damage = battleService.dealDamage(workout.durationMinutes, workout.difficulty);
    if (damage > 0) {
      updatedUser = updatedUser.copyWith(
        bossDamageDealt: updatedUser.bossDamageDealt + damage,
      );
    }

    battleService.updateQuestProgress('daily_champion', 1);
    battleService.updateQuestProgress('week_warrior', 1);

    final newAchievements = AchievementSystem.checkNewAchievements(
      updatedUser, updatedUser.achievements,
    );

    if (newAchievements.isNotEmpty) {
      updatedUser = updatedUser.copyWith(
        achievements: [...updatedUser.achievements, ...newAchievements],
      );
      _recentAchievements = newAchievements;
    }

    await authService.updateUser(updatedUser);
    _activeSession = null;
    notifyListeners();
  }

  WorkoutSession startWorkout(WorkoutModel workout) {
    _activeSession = workoutService.startSession(workout);
    notifyListeners();
    return _activeSession!;
  }

  void updatePoseResult(PoseEstimationResult? result) {
    _lastPoseResult = result;
    notifyListeners();
  }

  ConciergeResponse processConciergeMessage(String message) {
    final response = concierge.processMessage(message);
    if (response.hasWorkout && response.generatedWorkout != null) {
      workoutService.addWorkout(response.generatedWorkout!);
    }
    notifyListeners();
    return response;
  }

  WorkoutModel generateAiWorkout({
    int durationMinutes = 3,
    String targetArea = 'Full Body',
    String difficulty = 'Medium',
  }) {
    final workout = workoutService.generateAiWorkout(
      durationMinutes: durationMinutes,
      targetArea: targetArea,
      difficulty: difficulty,
    );
    notifyListeners();
    return workout;
  }

  void clearRecentAchievements() {
    _recentAchievements = [];
    notifyListeners();
  }

  double get levelProgress => user.levelProgress;
  int get streakMultiplier {
    if (user.currentStreak >= 30) return 3;
    if (user.currentStreak >= 14) return 2;
    if (user.currentStreak >= 7) return 2;
    if (user.currentStreak >= 3) return 1;
    return 1;
  }
}
