import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:microfit_app/core/providers/app_state.dart';
import 'package:microfit_app/widgets/workout_card.dart';

class WorkoutListScreen extends StatelessWidget {
  const WorkoutListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final workouts = state.workouts;

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Workouts'),
        backgroundColor: const Color(0xFF16213e),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              final workout = state.generateAiWorkout();
              state.startWorkout(workout);
              Navigator.pushNamed(context, '/workout');
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('All Workouts',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          Expanded(
            child: workouts.isEmpty
                ? const Center(child: Text('No workouts yet. Generate one!',
                    style: TextStyle(color: Colors.white54, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: workouts.length,
                    itemBuilder: (context, index) {
                      final w = workouts[index];
                      return WorkoutCard(
                        title: w.title,
                        duration: '${w.durationMinutes} min',
                        difficulty: w.difficulty,
                        category: w.category,
                        isAiGenerated: w.isAiGenerated,
                        onTap: () {
                          state.startWorkout(w);
                          Navigator.pushNamed(context, '/workout');
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
