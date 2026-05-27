import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';
import 'package:microfit_app/widgets/streak_widget.dart';
import 'package:microfit_app/widgets/workout_card.dart';
import 'package:microfit_app/widgets/animated_bottom_nav_bar.dart';
import 'workout_list_screen.dart';
import 'battle_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;

    final screens = <Widget>[
      _buildHomeContent(context, state, user),
      const WorkoutListScreen(),
      const BattleScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: AnimatedBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context, AppState state, dynamic user) {
    final workouts = state.workouts.take(4).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220,
          backgroundColor: const Color(0xFF16213e),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Welcome back${user.name.isNotEmpty ? ', ${user.name.split(' ')[0]}' : ''}!',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.currentStreak > 0
                          ? '🔥 ${user.currentStreak}-day streak! Keep it going!'
                          : 'Ready for your next micro-workout?',
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StreakWidget(
                  currentStreak: user.currentStreak,
                  longestStreak: user.longestStreak,
                  level: user.level,
                  experience: user.experience,
                  nextLevelExp: user.nextLevelExp,
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Quick Start',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _buildQuickButton(context, '1 min', Icons.flash_on, const Color(0xFFFF6B6B), 1)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildQuickButton(context, '3 min', Icons.coffee, const Color(0xFF4CAF50), 3)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildQuickButton(context, '5 min', Icons.bolt, const Color(0xFFFF9800), 5)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/concierge'),
                    icon: const Icon(Icons.smart_toy, size: 20),
                    label: const Text('AI Workout Concierge'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9C27B0),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Recent Workouts',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              ...workouts.map((w) => WorkoutCard(
                title: w.title,
                duration: '${w.durationMinutes} min',
                difficulty: w.difficulty,
                category: w.category,
                onTap: () {
                  state.startWorkout(w);
                  Navigator.pushNamed(context, '/workout');
                },
              )),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickButton(BuildContext context, String label, IconData icon, Color color, int minutes) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            final state = context.read<AppState>();
            final workout = state.generateAiWorkout(durationMinutes: minutes);
            state.startWorkout(workout);
            Navigator.pushNamed(context, '/workout');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            child: Column(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
