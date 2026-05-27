import 'dart:math';
import '../models/user_model.dart';

class StreakSystem {
  static const int _restThresholdHours = 36;

  StreakUpdateResult updateStreak(UserModel user, DateTime workoutDate) {
    final lastWorkout = user.lastWorkoutDate;
    final diff = workoutDate.difference(lastWorkout);
    final hoursSinceLast = diff.inHours;

    if (hoursSinceLast < 1) {
      return StreakUpdateResult(
        newStreak: user.currentStreak,
        streakBroken: false,
        isNew: false,
        message: 'Already logged today!',
        flamesGained: 0,
      );
    }

    if (hoursSinceLast <= _restThresholdHours) {
      final newStreak = user.currentStreak + 1;
      final newLongest = max(newStreak, user.longestStreak);
      final flames = _calculateFlames(newStreak);

      var message = '';
      if (newStreak == 1) message = 'First workout logged! 🔥';
      else if (newStreak == 3) message = '3-day streak! You\'re on fire! 🔥🔥🔥';
      else if (newStreak == 7) message = 'One week streak! Unstoppable! 💪';
      else if (newStreak == 14) message = 'Two week streak! Legendary! ⭐';
      else if (newStreak == 21) message = '21-day habit formed! 👑';
      else if (newStreak == 30) message = '30-DAY STREAK! FITNESS GOD MODE! 🏆';
      else if (newStreak % 10 == 0) message = '$newStreak-day streak! Keep going! 🎯';
      else message = 'Streak: $newStreak days! 🔥';

      return StreakUpdateResult(
        newStreak: newStreak,
        newLongestStreak: newLongest,
        streakBroken: false,
        isNew: true,
        message: message,
        flamesGained: flames,
        multiplier: _getStreakMultiplier(newStreak),
      );
    } else {
      return StreakUpdateResult(
        newStreak: 1,
        streakBroken: true,
        isNew: true,
        message: 'Streak reset! But you\'re back — that\'s what matters! 💪',
        flamesGained: 1,
        multiplier: 1.0,
      );
    }
  }

  int _calculateFlames(int streak) {
    if (streak <= 1) return 1;
    if (streak <= 3) return 2;
    if (streak <= 7) return 3;
    if (streak <= 14) return 4;
    if (streak <= 21) return 5;
    if (streak <= 30) return 6;
    return 7;
  }

  double _getStreakMultiplier(int streak) {
    if (streak >= 30) return 3.0;
    if (streak >= 14) return 2.5;
    if (streak >= 7) return 2.0;
    if (streak >= 3) return 1.5;
    return 1.0;
  }

  List<Map<String, dynamic>> getMilestones() {
    return [
      {'streak': 1, 'title': 'First Step', 'icon': '🌟', 'description': 'Complete your first workout'},
      {'streak': 3, 'title': 'Getting Started', 'icon': '🔥', 'description': '3-day streak'},
      {'streak': 7, 'title': 'Consistency King', 'icon': '💪', 'description': '7-day streak'},
      {'streak': 14, 'title': 'Dedicated', 'icon': '⭐', 'description': '14-day streak'},
      {'streak': 21, 'title': 'Habit Master', 'icon': '👑', 'description': '21-day streak'},
      {'streak': 30, 'title': 'Legend', 'icon': '🏆', 'description': '30-day streak'},
      {'streak': 50, 'title': 'Iron Will', 'icon': '⚔️', 'description': '50-day streak'},
      {'streak': 100, 'title': 'Century Club', 'icon': '💎', 'description': '100-day streak'},
    ];
  }
}

class StreakUpdateResult {
  final int newStreak;
  final int? newLongestStreak;
  final bool streakBroken;
  final bool isNew;
  final String message;
  final int flamesGained;
  final double multiplier;

  StreakUpdateResult({
    required this.newStreak,
    this.newLongestStreak,
    required this.streakBroken,
    required this.isNew,
    required this.message,
    this.flamesGained = 0,
    this.multiplier = 1.0,
  });
}
