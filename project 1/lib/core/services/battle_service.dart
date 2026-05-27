import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/battle_model.dart';

class BattleService {
  BossModel? _currentBoss;
  final List<QuestModel> _quests = [];
  static const _uuid = Uuid();
  final _random = Random();

  BossModel? get currentBoss => _currentBoss;
  List<QuestModel> get quests => List.unmodifiable(_quests);

  void initialize() {
    _currentBoss = BossModel(
      id: _uuid.v4(),
      name: 'The Couch Potato King',
      description: 'He thrives on your inactivity! Defeat him with micro-workouts!',
      maxHp: 10000,
      imageUrl: '',
      teams: [
        TeamModel(id: _uuid.v4(), name: 'Team Alpha', color: '#4CAF50', memberCount: 45, totalDamage: 7800),
        TeamModel(id: _uuid.v4(), name: 'Team Beta', color: '#FF6B6B', memberCount: 42, totalDamage: 7200),
      ],
    );

    _quests.addAll([
      QuestModel(id: _uuid.v4(), title: 'Daily Champion', description: 'Complete 3 workouts today', total: 3, color: '#4CAF50', type: QuestType.daily),
      QuestModel(id: _uuid.v4(), title: 'Week Warrior', description: 'Complete 5 workouts this week', total: 5, color: '#FF9800', type: QuestType.weekly),
      QuestModel(id: _uuid.v4(), title: 'Boss Slayer', description: 'Defeat the weekly boss', total: 1, color: '#FF6B6B', type: QuestType.boss),
    ]);
  }

  int dealDamage(int workoutDurationMinutes, String difficulty) {
    if (_currentBoss == null) return 0;

    final baseDamage = workoutDurationMinutes * 50;
    final difficultyMultiplier = <String, double>{
      'Easy': 1.0, 'Medium': 1.5, 'Hard': 2.0,
    };
    final damage = (baseDamage * (difficultyMultiplier[difficulty] ?? 1.0)).round();

    _currentBoss!.currentHp = (_currentBoss!.currentHp - damage).clamp(0, _currentBoss!.maxHp);
    return damage;
  }

  void updateQuestProgress(String questId, int increment) {
    final index = _quests.indexWhere((q) => q.id == questId);
    if (index == -1) return;

    final quest = _quests[index];
    _quests[index] = QuestModel(
      id: quest.id, title: quest.title, description: quest.description,
      progress: (quest.progress + increment).clamp(0, quest.total),
      total: quest.total, color: quest.color, type: quest.type,
    );
  }

  void completeDailyQuests() {
    for (var i = 0; i < _quests.length; i++) {
      if (_quests[i].type == QuestType.daily) {
        _quests[i] = QuestModel(
          id: _quests[i].id, title: _quests[i].title, description: _quests[i].description,
          progress: 0, total: _quests[i].total, color: _quests[i].color, type: _quests[i].type,
        );
      }
    }
  }

  BossModel spawnNewBoss() {
    final bossNames = [
      'The Procrastination Dragon',
      'Sir Sedentary',
      'The Laziness Leviathan',
      'Count Couchula',
      'The Inactivity Giant',
    ];

    _currentBoss = BossModel(
      id: _uuid.v4(),
      name: bossNames[_random.nextInt(bossNames.length)],
      description: 'A new challenge emerges! Defeat it with your workouts!',
      maxHp: 10000 + _random.nextInt(5000),
      imageUrl: '',
    );
    return _currentBoss!;
  }

  String getBossEmoji(double hpPercent) {
    if (hpPercent > 0.75) return '😤';
    if (hpPercent > 0.5) return '😰';
    if (hpPercent > 0.25) return '😨';
    if (hpPercent > 0.1) return '😱';
    return '💀';
  }

  String getDamageMessage(int damage) {
    if (damage >= 500) return 'CRITICAL HIT! 💥';
    if (damage >= 300) return 'Strong attack! ⚔️';
    if (damage >= 150) return 'Nice hit! 👊';
    return 'Damage dealt! 🎯';
  }

  List<Map<String, dynamic>> getLootCrate(int damage) {
    final loot = <Map<String, dynamic>>[];
    if (damage >= 500) {
      loot.add({'item': 'Legendary XP Boost', 'rarity': 'legendary', 'icon': '💎'});
      loot.add({'item': 'Gold Avatar Frame', 'rarity': 'rare', 'icon': '🖼️'});
    } else if (damage >= 300) {
      loot.add({'item': 'Rare Avatar Cosmetic', 'rarity': 'rare', 'icon': '🎭'});
    } else {
      loot.add({'item': 'Common XP Token', 'rarity': 'common', 'icon': '⭐'});
    }
    loot.add({'item': '${damage ~/ 10} Coins', 'rarity': 'common', 'icon': '🪙'});
    return loot;
  }
}
