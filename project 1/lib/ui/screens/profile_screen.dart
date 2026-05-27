import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF16213e),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(user.name, user.level, user.experience, user.nextLevelExp),
            const SizedBox(height: 24),
            _buildQuickStats(
              user.totalWorkouts,
              user.totalMinutes,
              user.totalCalories,
              user.currentStreak,
              user.longestStreak,
            ),
            const SizedBox(height: 24),
            _buildAchievementsSection(context, user.achievements),
            const SizedBox(height: 24),
            _buildRecentActivity(state),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String name, int level, int exp, int nextExp) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.person, color: Color(0xFF4CAF50), size: 40),
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Level $level', style: const TextStyle(fontSize: 16, color: Colors.white70)),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$exp / $nextExp XP', style: const TextStyle(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: exp / nextExp,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(int workouts, int minutes, int calories, int streak, int longestStreak) {
    final stats = [
      {'label': 'Workouts', 'value': '$workouts', 'icon': Icons.fitness_center},
      {'label': 'Minutes', 'value': '$minutes', 'icon': Icons.timer},
      {'label': 'Calories', 'value': '$calories', 'icon': Icons.local_fire_department},
      {'label': 'Streak', 'value': '$streak days', 'icon': Icons.trending_up},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Stats',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
            ),
            itemCount: stats.length,
            itemBuilder: (_, i) => _buildStatCard(stats[i]['icon'] as IconData, stats[i]['value'] as String, stats[i]['label'] as String),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4CAF50), size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(BuildContext context, List<String> earnedAchievements) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Achievements',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: List.generate(8, (i) {
              final names = ['First Step', 'On A Roll', 'Consistency', 'Dedicated', 'Double Digits', 'Apprentice', 'Fitness Expert', 'Boss Brawler'];
              final icons = ['🌟', '🔥', '💪', '⭐', '🎯', '👑', '🏆', '⚔️'];
              final earned = i < earnedAchievements.length;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: earned ? const Color(0xFF4CAF50) : const Color(0xFF16213e),
                  borderRadius: BorderRadius.circular(20),
                  border: !earned ? Border.all(color: Colors.white12) : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(icons[i], style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Text(names[i],
                        style: TextStyle(
                          color: earned ? Colors.white : Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        )),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(AppState state) {
    final recentSessions = state.sessions.reversed.take(5).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recent Activity',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 12),
          if (recentSessions.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF16213e),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('No workouts yet. Start your first one!',
                    style: TextStyle(color: Colors.white54)),
              ),
            )
          else
            ...recentSessions.map((s) {
              final workout = state.workouts.where((w) => w.id == s.workoutId).firstOrNull;
              final isToday = s.startTime.day == DateTime.now().day &&
                  s.startTime.month == DateTime.now().month &&
                  s.startTime.year == DateTime.now().year;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF16213e),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: s.completed ? const Color(0xFF4CAF50) : Colors.orange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(s.completed ? Icons.check : Icons.hourglass_empty,
                          color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(workout?.title ?? 'Unknown Workout',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('${s.durationSeconds ~/ 60}m ${s.durationSeconds % 60}s · ${s.caloriesBurned} cal',
                              style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                        ],
                      ),
                    ),
                    Text(
                      isToday
                          ? '${s.startTime.hour}:${s.startTime.minute.toString().padLeft(2, '0')}'
                          : '${s.startTime.month}/${s.startTime.day}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
