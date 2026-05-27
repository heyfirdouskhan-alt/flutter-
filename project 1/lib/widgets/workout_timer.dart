import 'package:flutter/material.dart';

class WorkoutTimer extends StatelessWidget {
  final int duration;
  final bool isActive;
  final Function(bool completed) onTimerComplete;

  const WorkoutTimer({
    super.key,
    required this.duration,
    required this.isActive,
    required this.onTimerComplete,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
