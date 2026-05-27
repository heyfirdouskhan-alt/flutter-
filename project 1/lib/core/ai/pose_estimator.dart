class PoseEstimationResult {
  final String exerciseName;
  final double formScore;
  final int repCount;
  final List<String> corrections;
  final bool isInProperForm;

  PoseEstimationResult({
    required this.exerciseName,
    this.formScore = 1.0,
    this.repCount = 0,
    this.corrections = const [],
    this.isInProperForm = true,
  });
}

class PoseEstimator {
  static const double _goodFormThreshold = 0.8;
  static const double _acceptableFormThreshold = 0.5;

  PoseEstimationResult analyzeForm({
    required String exerciseName,
    required List<Map<String, double>> jointAngles,
    required String difficulty,
  }) {
    final corrections = <String>[];
    var score = 1.0;

    if (jointAngles.isEmpty) {
      return PoseEstimationResult(
        exerciseName: exerciseName,
        formScore: 0.5,
        corrections: ['Unable to detect body position'],
        isInProperForm: false,
      );
    }

    final avgAngle = jointAngles.fold<double>(
      0.0, (sum, angle) => sum + (angle['angle'] ?? 0),
    ) / jointAngles.length;

    switch (exerciseName.toLowerCase()) {
      case 'plank':
        final hipAngle = jointAngles.isNotEmpty ? (jointAngles[0]['angle'] ?? 180) : 180;
        if (hipAngle < 160) {
          score -= 0.2;
          corrections.add('Hips are too low — squeeze glutes');
        } else if (hipAngle > 200) {
          score -= 0.2;
          corrections.add('Hips are too high — lower them');
        }
        if (avgAngle < 150) {
          score -= 0.1;
          corrections.add('Keep body in straight line');
        }
        break;

      case 'push-ups':
      case 'pushup':
      case 'push ups':
        if (avgAngle < 70) {
          score -= 0.15;
          corrections.add('Elbows flaring out — keep at 45 degrees');
        }
        if (avgAngle < 30) {
          score -= 0.1;
          corrections.add('Not going deep enough — lower chest to floor');
        }
        break;

      case 'squats':
      case 'squat':
      case 'bodyweight squats':
        if (avgAngle > 100) {
          score -= 0.2;
          corrections.add('Go deeper — thighs parallel to floor');
        }
        if (avgAngle < 40) {
          score -= 0.1;
          corrections.add('Knees tracking too far forward');
        }
        break;

      case 'lunges':
      case 'lunge':
        if (avgAngle < 70 || avgAngle > 110) {
          score -= 0.15;
          corrections.add('Front knee should be at 90 degrees');
        }
        break;
    }

    if (difficulty == 'Hard' && score < _acceptableFormThreshold) {
      corrections.add('Consider lowering difficulty for better form');
    }

    final repCount = _estimateRepCount(jointAngles);

    return PoseEstimationResult(
      exerciseName: exerciseName,
      formScore: score.clamp(0.0, 1.0),
      repCount: repCount,
      corrections: corrections,
      isInProperForm: score >= _goodFormThreshold,
    );
  }

  int _estimateRepCount(List<Map<String, double>> jointAngles) {
    if (jointAngles.length < 3) return 0;
    var cycles = 0;
    var increasing = true;

    for (var i = 1; i < jointAngles.length; i++) {
      final prev = jointAngles[i - 1]['angle'] ?? 0;
      final curr = jointAngles[i]['angle'] ?? 0;

      if (increasing && curr < prev - 5) {
        increasing = false;
      } else if (!increasing && curr > prev + 5) {
        increasing = true;
        cycles++;
      }
    }

    return cycles ~/ 2;
  }

  Map<String, String> getFormTips(String exerciseName) {
    switch (exerciseName.toLowerCase()) {
      case 'plank':
        return {
          'Alignment': 'Body should form straight line from head to heels',
          'Breathing': 'Breathe steadily through the hold',
          'Core': 'Pull belly button toward spine',
        };
      case 'push-ups':
      case 'pushup':
        return {
          'Elbows': 'Keep elbows at 45 degrees from body',
          'Back': 'Don\'t let hips sag or pike up',
          'Range': 'Lower chest to just above floor',
        };
      case 'squats':
      case 'squat':
        return {
          'Knees': 'Track over toes, don\'t cave inward',
          'Depth': 'Go to at least parallel',
          'Chest': 'Keep chest up, don\'t round forward',
        };
      default:
        return {
          'Form': 'Focus on controlled movements',
          'Breathing': 'Don\'t hold your breath',
          'Pace': 'Quality over speed',
        };
    }
  }
}
