import '../gamification/streak_system.dart';
import '../models/user_model.dart';

class StreakService {
  final StreakSystem _streakSystem = StreakSystem();

  StreakUpdateResult processWorkout(UserModel user, DateTime workoutDate) {
    return _streakSystem.updateStreak(user, workoutDate);
  }

  List<Map<String, dynamic>> getMilestones() {
    return _streakSystem.getMilestones();
  }

  bool shouldShowReminder(UserModel user) {
    if (user.lastWorkoutDate == null) return true;
    final hoursSinceLastWorkout = DateTime.now().difference(user.lastWorkoutDate).inHours;
    return hoursSinceLastWorkout >= 22;
  }

  String getReminderMessage(UserModel user) {
    if (!shouldShowReminder(user)) return '';

    final hoursSinceLastWorkout = DateTime.now().difference(user.lastWorkoutDate).inHours;

    if (hoursSinceLastWorkout >= 24 && hoursSinceLastWorkout < 36) {
      return 'Your streak is at risk! Quick workout to keep it alive 🔥';
    } else if (hoursSinceLastWorkout >= 36) {
      return 'Miss us? Start a new streak today! 💪';
    } else if (hoursSinceLastWorkout >= 20) {
      return 'Almost bedtime! Perfect time for a quick stretch 🌙';
    } else if (hoursSinceLastWorkout >= 16) {
      return 'Afternoon slump? 2 minutes can re-energize you! ⚡';
    } else if (hoursSinceLastWorkout >= 12) {
      return 'Lunch break idea: 3 min micro-workout! 🥗';
    } else {
      return 'Time for a quick movement break! 🏃';
    }
  }
}
