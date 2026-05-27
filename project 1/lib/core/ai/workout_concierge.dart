import 'package:uuid/uuid.dart';
import '../models/workout_model.dart';
import 'workout_generator.dart';

class ConciergeResponse {
  final String message;
  final WorkoutModel? generatedWorkout;
  final bool hasWorkout;
  final List<String> suggestions;

  ConciergeResponse({
    required this.message,
    this.generatedWorkout,
    this.hasWorkout = false,
    this.suggestions = const [],
  });
}

class WorkoutConcierge {
  static final _uuid = Uuid();

  static final Map<String, List<String>> _keywordResponses = {
    'sore': [
      'Take it easy today! Try some gentle stretches and mobility work.',
      'Listen to your body. Here\'s a recovery-focused routine.',
      'Active recovery is smart. Let\'s do some light movement.',
    ],
    'tired': [
      'A gentle 2-minute stretch can boost your energy more than coffee!',
      'Low energy? Let\'s do something very light to get blood flowing.',
      'Perfect time for some desk-friendly mobility work.',
    ],
    'energ': [
      'Channel that energy! Let\'s do a quick but intense session.',
      'Let\'s capitalize on that! Here\'s a power-packed micro-workout.',
      'Full speed ahead! Quick HIIT session coming right up.',
    ],
    'time': [
      'Short on time? Even 1 minute makes a difference. Here\'s a micro-burst.',
      'No problem. Here\'s a workout that fits your schedule perfectly.',
      'Every minute counts. Quick and effective coming up.',
    ],
    'motivat': [
      'You\'ve got this! Your streak is counting on you.',
      'The hardest part is starting. Just 1 minute — you can do anything for 60 seconds!',
      'Your future self will thank you for this one minute.',
    ],
    'arm': [
      'Upper body time! Let\'s work those arms with bodyweight moves.',
      'Arms day! Push-ups and tricep work incoming.',
    ],
    'leg': [
      'Lower body time! Squats and lunges coming up.',
      'Leg day express! No equipment needed.',
    ],
    'core': [
      'Core time! Let\'s strengthen that midsection.',
      'Planks and more planks — but make it fun!',
    ],
    'back': [
      'Let\'s open up your back with some mobility work.',
      'Back relief routine — desk worker approved.',
    ],
    'stretch': [
      'Flexibility focus. Let\'s loosen up those muscles.',
      'Stretching is self-care. Here\'s a quick mobility routine.',
    ],
    'morn': [
      'Morning boost! Wake up your body gently.',
      'Perfect start to your day with this quick routine.',
    ],
    'night': [
      'Wind down with some gentle stretches before bed.',
      'Evening unwinding routine — release the day\'s tension.',
    ],
  };

  ConciergeResponse processMessage(String message) {
    final lower = message.toLowerCase();

    if (lower.contains('hello') || lower.contains('hi ') || lower.contains('hey')) {
      return ConciergeResponse(
        message: 'Hey there! 👋 Ready for a micro-workout? Tell me how much time you have, how you\'re feeling, or what you want to work on!',
        suggestions: ['I have 3 minutes', 'I feel tired', 'Work my core'],
      );
    }

    if (lower.contains('help') || lower.contains('what can')) {
      return ConciergeResponse(
        message: 'I can create custom micro-workouts for you! Try:\n\n• "I have 2 minutes for core"\n• "I feel sore, give me stretches"\n• "Something intense for 5 minutes"\n• "Upper body with no equipment"',
        suggestions: ['2 min core', 'Sore stretches', '5 min intense'],
      );
    }

    if (lower.contains('thanks') || lower.contains('thank')) {
      return ConciergeResponse(
        message: 'You\'re welcome! Keep up the great work 💪',
      );
    }

    return _parseWorkoutRequest(message);
  }

  ConciergeResponse _parseWorkoutRequest(String message) {
    final lower = message.toLowerCase();
    var selectedResponse = '';

    for (final entry in _keywordResponses.entries) {
      if (lower.contains(entry.key)) {
        selectedResponse = entry.value[_uuid.hash.abs() % entry.value.length];
        break;
      }
    }

    var duration = 3;
    var targetArea = 'Full Body';
    var difficulty = 'Medium';
    var soreness = '';

    final durationMatch = RegExp(r'(\d+)\s*min').firstMatch(lower);
    if (durationMatch != null) {
      duration = int.parse(durationMatch.group(1)!);
      if (duration < 1) duration = 1;
      if (duration > 15) duration = 15;
    }

    if (lower.contains('core') || lower.contains('abs') || lower.contains('belly')) {
      targetArea = 'Core';
    } else if (lower.contains('arm') || lower.contains('upper') || lower.contains('push')) {
      targetArea = 'Upper Body';
    } else if (lower.contains('leg') || lower.contains('lower') || lower.contains('squat')) {
      targetArea = 'Lower Body';
    } else if (lower.contains('stretch') || lower.contains('flexib') || lower.contains('mobil')) {
      targetArea = 'Flexibility';
    }

    if (lower.contains('easy') || lower.contains('gentle') || lower.contains('light')) {
      difficulty = 'Easy';
    } else if (lower.contains('hard') || lower.contains('intense') || lower.contains('tough')) {
      difficulty = 'Hard';
    }

    if (lower.contains('sore') || lower.contains('tired')) {
      soreness = lower;
      difficulty = 'Easy';
      targetArea = 'Flexibility';
    }

    if (selectedResponse.isEmpty) {
      selectedResponse = 'Got it! Here\'s a $duration-minute $difficulty workout for your $targetArea.';
    }

    final workout = WorkoutGenerator.generateAiWorkout(
      durationMinutes: duration,
      targetArea: targetArea,
      difficulty: difficulty,
      sorenessNote: soreness,
    );

    final suggestions = <String>[];
    if (duration < 5) suggestions.add('Make it 5 min');
    if (difficulty == 'Easy') suggestions.add('Harder version');
    suggestions.add('Try ${targetArea == 'Core' ? 'Upper Body' : 'Core'}');

    return ConciergeResponse(
      message: selectedResponse,
      generatedWorkout: workout,
      hasWorkout: true,
      suggestions: suggestions,
    );
  }
}
