class BossModel {
  final String id;
  final String name;
  final String description;
  final int maxHp;
  int currentHp;
  final String imageUrl;
  final DateTime weekStart;
  final DateTime weekEnd;
  final List<TeamModel> teams;
  final Map<String, int> rewards;

  BossModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.maxHp,
    this.currentHp = 0,
    this.imageUrl = '',
    DateTime? weekStart,
    DateTime? weekEnd,
    this.teams = const [],
    this.rewards = const {'experience': 500, 'coins': 100},
  })  : currentHp = currentHp > 0 ? currentHp : maxHp,
        weekStart = weekStart ?? DateTime.now().subtract(const Duration(days: DateTime.now().weekday - 1)),
        weekEnd = weekEnd ?? DateTime.now().add(const Duration(days: 7 - DateTime.now().weekday));
}

class TeamModel {
  final String id;
  final String name;
  final String color;
  final List<String> memberIds;
  final int totalDamage;
  final int memberCount;

  TeamModel({
    required this.id,
    required this.name,
    this.color = '#4CAF50',
    this.memberIds = const [],
    this.totalDamage = 0,
    this.memberCount = 0,
  });

  double get contributionPercent => memberCount > 0 ? totalDamage / memberCount : 0;
}

class QuestModel {
  final String id;
  final String title;
  final String description;
  final int progress;
  final int total;
  final String color;
  final int experienceReward;
  final QuestType type;

  QuestModel({
    required this.id,
    required this.title,
    required this.description,
    this.progress = 0,
    required this.total,
    this.color = '#4CAF50',
    this.experienceReward = 100,
    this.type = QuestType.daily,
  });

  double get progressPercent => total > 0 ? progress / total : 0.0;
  bool get isCompleted => progress >= total;
}

enum QuestType { daily, weekly, boss }
