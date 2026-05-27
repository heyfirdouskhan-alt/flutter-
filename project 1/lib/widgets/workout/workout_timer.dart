import 'dart:async';
import 'package:flutter/material.dart';

class WorkoutTimerWidget extends StatefulWidget {
  final int duration;
  final bool isActive;
  final Function(bool completed) onTimerComplete;

  const WorkoutTimerWidget({
    super.key,
    required this.duration,
    required this.isActive,
    required this.onTimerComplete,
  });

  @override
  State<WorkoutTimerWidget> createState() => _WorkoutTimerWidgetState();
}

class _WorkoutTimerWidgetState extends State<WorkoutTimerWidget> {
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.duration;
  }

  @override
  void didUpdateWidget(WorkoutTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _resetTimer();
    }
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        _startCountdown();
      } else {
        _pauseCountdown();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = widget.duration;
      _completed = false;
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _completed = true;
        });
        widget.onTimerComplete(true);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pauseCountdown() {
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _remainingSeconds / widget.duration;
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeString = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final color = _completed
        ? const Color(0xFF4CAF50)
        : _remainingSeconds <= 5
            ? const Color(0xFFFF6B6B)
            : const Color(0xFF4CAF50);

    return Column(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              Text(
                timeString,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (_completed)
                const Positioned(
                  bottom: 12,
                  child: Text('DONE!', style: TextStyle(fontSize: 10, color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _completed ? 'Exercise Complete' : widget.isActive ? 'Go! Go! Go!' : 'Press Start',
          style: TextStyle(
            fontSize: 14,
            color: _completed ? const Color(0xFF4CAF50) : Colors.grey[400],
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
