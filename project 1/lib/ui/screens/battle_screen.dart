import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';
import 'package:microfit_app/core/models/battle_model.dart';
import 'package:microfit_app/widgets/battle/boss_widget.dart';
import 'package:microfit_app/widgets/battle/quest_card.dart';

class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final boss = state.currentBoss;
    final quests = state.quests;
    final user = state.user;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Battle Arena'),
        backgroundColor: const Color(0xFF16213e),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (boss != null) BossWidget(boss: boss, userDamage: user.bossDamageDealt),
            const SizedBox(height: 24),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Active Quests',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 12),
            if (quests.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF16213e),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('No active quests', style: TextStyle(color: Colors.white54)),
                ),
              )
            else
              ...quests.map((q) => QuestCard(quest: q)),
            const SizedBox(height: 24),
            _buildLeaderboardPreview(context, boss),
            const SizedBox(height: 24),
            _buildBattleInfoCard(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardPreview(BuildContext context, BossModel? boss) {
    if (boss == null || boss.teams.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Team Leaderboard',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),
        ...boss.teams.map((team) {
          final color = _parseColor(team.color);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF16213e),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  width: 4, height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(team.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                      Text('${team.memberCount} members',
                          style: const TextStyle(fontSize: 12, color: Colors.white54)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${team.totalDamage}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('damage', style: const TextStyle(fontSize: 12, color: Colors.white54)),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBattleInfoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF4CAF50).withOpacity(0.2), const Color(0xFF2E7D32).withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.help_outline, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text('How Battles Work',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Complete workouts to deal damage to the weekly boss! '
            'Join a team, compete on the leaderboard, and unlock loot crates '
            'when the boss is defeated. Every workout counts!',
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final state = context.read<AppState>();
                final workout = state.generateAiWorkout();
                state.startWorkout(workout);
                Navigator.pushNamed(context, '/workout');
              },
              icon: const Icon(Icons.fitness_center),
              label: const Text('Start Workout to Battle!'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
