import '../models/user_model.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool Function(UserModel user) condition;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.icon = '⭐',
    required this.condition,
  });
}

class AchievementSystem {
  static final List<Achievement> achievements = [
    Achievement(
      id: 'first_workout', title: 'First Workout', description: 'Complete your first micro-workout',
      icon: '🌟', condition: (user) => user.totalWorkouts >= 1,
    ),
    Achievement(
      id: 'streak_3', title: 'On A Roll', description: 'Reach a 3-day streak',
      icon: '🔥', condition: (user) => user.currentStreak >= 3,
    ),
    Achievement(
      id: 'streak_7', title: 'Consistency King', description: 'Reach a 7-day streak',
      icon: '💪', condition: (user) => user.currentStreak >= 7,
    ),
    Achievement(
      id: 'streak_30', title: 'Fitness Legend', description: 'Reach a 30-day streak',
      icon: '🏆', condition: (user) => user.currentStreak >= 30,
    ),
    Achievement(
      id: 'workout_10', title: 'Double Digits', description: 'Complete 10 workouts',
      icon: '🎯', condition: (user) => user.totalWorkouts >= 10,
    ),
    Achievement(
      id: 'workout_50', title: 'Fitness Enthusiast', description: 'Complete 50 workouts',
      icon: '💫', condition: (user) => user.totalWorkouts >= 50,
    ),
    Achievement(
      id: 'workout_100', title: 'Century Club', description: 'Complete 100 workouts',
      icon: '💎', condition: (user) => user.totalWorkouts >= 100,
    ),
    Achievement(
      id: 'level_5', title: 'Apprentice', description: 'Reach level 5',
      icon: '⭐', condition: (user) => user.level >= 5,
    ),
    Achievement(
      id: 'level_10', title: 'Fitness Expert', description: 'Reach level 10',
      icon: '👑', condition: (user) => user.level >= 10,
    ),
    Achievement(
      id: 'early_bird', title: 'Early Bird', description: 'Complete a workout before 7 AM',
      icon: '🌅', condition: (_) => false,
    ),
    Achievement(
      id: 'night_owl', title: 'Night Owl', description: 'Complete a workout after 10 PM',
      icon: '🦉', condition: (_) => false,
    ),
    Achievement(
      id: 'boss_damage_100', title: 'Boss Brawler', description: 'Deal 100 damage to a boss',
      icon: '⚔️', condition: (user) => user.bossDamageDealt >= 100,
    ),
    Achievement(
      id: 'boss_damage_1000', title: 'Boss Slayer', description: 'Deal 1,000 damage to a boss',
      icon: '🗡️', condition: (user) => user.bossDamageDealt >= 1000,
    ),
    Achievement(
      id: 'variety', title: 'Well Rounded', description: 'Try 5 different exercise categories',
      icon: '🌈', condition: (user) => user.exerciseHistory.length >= 5,
    ),
  ];

  static List<String> checkNewAchievements(UserModel user, List<String> currentAchievements) {
    final newOnes = <String>[];
    for (final achievement in achievements) {
      if (!currentAchievements.contains(achievement.id) && achievement.condition(user)) {
        newOnes.add(achievement.id);
      }
    }
    return newOnes;
  }

  static Achievement? getAchievementById(String id) {
    try {
      return achievements.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
