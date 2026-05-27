class UserModel {
  final String id;
  final String name;
  final String email;
  final int level;
  final int experience;
  final int nextLevelExp;
  final int currentStreak;
  final int longestStreak;
  final int totalWorkouts;
  final int totalMinutes;
  final int totalCalories;
  final DateTime lastWorkoutDate;
  final List<String> achievements;
  final String? teamId;
  final int bossDamageDealt;
  final Map<String, int> exerciseHistory;

  UserModel({
    required this.id,
    this.name = 'Fitness Warrior',
    this.email = '',
    this.level = 1,
    this.experience = 0,
    this.nextLevelExp = 500,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalWorkouts = 0,
    this.totalMinutes = 0,
    this.totalCalories = 0,
    DateTime? lastWorkoutDate,
    this.achievements = const [],
    this.teamId,
    this.bossDamageDealt = 0,
    this.exerciseHistory = const {},
  }) : lastWorkoutDate = lastWorkoutDate ?? DateTime.now().subtract(const Duration(days: 2));

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    int? level,
    int? experience,
    int? nextLevelExp,
    int? currentStreak,
    int? longestStreak,
    int? totalWorkouts,
    int? totalMinutes,
    int? totalCalories,
    DateTime? lastWorkoutDate,
    List<String>? achievements,
    String? teamId,
    int? bossDamageDealt,
    Map<String, int>? exerciseHistory,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      nextLevelExp: nextLevelExp ?? this.nextLevelExp,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      totalCalories: totalCalories ?? this.totalCalories,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
      achievements: achievements ?? this.achievements,
      teamId: teamId ?? this.teamId,
      bossDamageDealt: bossDamageDealt ?? this.bossDamageDealt,
      exerciseHistory: exerciseHistory ?? this.exerciseHistory,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'level': level,
    'experience': experience,
    'nextLevelExp': nextLevelExp,
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    'totalWorkouts': totalWorkouts,
    'totalMinutes': totalMinutes,
    'totalCalories': totalCalories,
    'lastWorkoutDate': lastWorkoutDate.toIso8601String(),
    'achievements': achievements,
    'teamId': teamId,
    'bossDamageDealt': bossDamageDealt,
    'exerciseHistory': exerciseHistory,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'] ?? 'Fitness Warrior',
    email: json['email'] ?? '',
    level: json['level'] ?? 1,
    experience: json['experience'] ?? 0,
    nextLevelExp: json['nextLevelExp'] ?? 500,
    currentStreak: json['currentStreak'] ?? 0,
    longestStreak: json['longestStreak'] ?? 0,
    totalWorkouts: json['totalWorkouts'] ?? 0,
    totalMinutes: json['totalMinutes'] ?? 0,
    totalCalories: json['totalCalories'] ?? 0,
    lastWorkoutDate: json['lastWorkoutDate'] != null
        ? DateTime.parse(json['lastWorkoutDate'])
        : DateTime.now().subtract(const Duration(days: 2)),
    achievements: List<String>.from(json['achievements'] ?? []),
    teamId: json['teamId'],
    bossDamageDealt: json['bossDamageDealt'] ?? 0,
    exerciseHistory: Map<String, int>.from(json['exerciseHistory'] ?? {}),
  );

  double get levelProgress => experience / nextLevelExp;
}
