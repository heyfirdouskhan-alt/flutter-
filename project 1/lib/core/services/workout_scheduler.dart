class WorkoutScheduler {
  final List<TimeSlot> _availableSlots = [];

  List<TimeSlot> get availableSlots => List.unmodifiable(_availableSlots);

  void findFreeSlots(List<CalendarEvent> events, int minGapMinutes) {
    _availableSlots.clear();
    final sorted = List<CalendarEvent>.from(events)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    if (sorted.isEmpty) {
      _availableSlots.add(TimeSlot(
        startTime: DateTime.now(),
        endTime: DateTime.now().add(const Duration(hours: 8)),
        durationMinutes: 5,
      ));
      return;
    }

    var lastEnd = DateTime.now();
    for (final event in sorted) {
      final gap = event.startTime.difference(lastEnd).inMinutes;
      if (gap >= minGapMinutes) {
        _availableSlots.add(TimeSlot(
          startTime: lastEnd,
          endTime: event.startTime,
          durationMinutes: gap,
        ));
      }
      if (event.endTime.isAfter(lastEnd)) {
        lastEnd = event.endTime;
      }
    }
  }

  List<TimeSlot> getIdealSlots({int minDuration = 3}) {
    return _availableSlots
        .where((slot) => slot.durationMinutes >= minDuration)
        .toList()
      ..sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
  }
}

class TimeSlot {
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
  });

  String get formattedTime {
    final hour = startTime.hour > 12 ? startTime.hour - 12 : startTime.hour;
    final amPm = startTime.hour >= 12 ? 'PM' : 'AM';
    return '${hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')} $amPm';
  }
}

class CalendarEvent {
  final String title;
  final DateTime startTime;
  final DateTime endTime;

  CalendarEvent({
    required this.title,
    required this.startTime,
    required this.endTime,
  });
}
