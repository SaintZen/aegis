/// Pure local math for the contemporaneous personal log.
/// Zero AI. Deterministic: ties break to the earliest day / lowest hour.
class PersonalLogSummary {
  PersonalLogSummary._();

  static const int windowDays = 30;

  static const List<String> hollowStates = [
    'Implicit',
    'Triggered',
    'Overload',
    'Vigilance',
    'Unknown',
  ];

  /// One-line key for a 12-minute physician / HR read.
  static const String legendLine =
      'LEGEND: Implicit = body-held reaction, no attached memory; '
      'Triggered = present cue echoed a prior pattern; '
      'Overload = reaction outran processing; '
      'Vigilance = scanning for threat with no confirmed source; '
      'Unknown = signal with no classified cause.';

  static String normalizeState(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Unknown';
    final key = raw.trim().toLowerCase();
    for (final label in hollowStates) {
      if (label.toLowerCase() == key) return label;
    }
    return 'Unknown';
  }

  static PersonalLogWindow compute({
    required DateTime now,
    required List<DateTime> eventTimes,
    required List<DateTime> hollowTimes,
    required List<String?> hollowStatesForEvents,
  }) {
    assert(hollowTimes.length == hollowStatesForEvents.length);
    final start = now.subtract(const Duration(days: windowDays));
    final inWindow = eventTimes.where((t) => !t.isBefore(start) && !t.isAfter(now));

    final dayCounts = <DateTime, int>{};
    final hourCounts = <int, int>{};
    for (final t in inWindow) {
      final day = DateTime(t.year, t.month, t.day);
      dayCounts[day] = (dayCounts[day] ?? 0) + 1;
      hourCounts[t.hour] = (hourCounts[t.hour] ?? 0) + 1;
    }

    DateTime? peakDay;
    var peakDayCount = 0;
    final days = dayCounts.keys.toList()..sort();
    for (final day in days) {
      final count = dayCounts[day]!;
      if (count > peakDayCount) {
        peakDay = day;
        peakDayCount = count;
      }
    }

    int? peakHour;
    var peakHourCount = 0;
    for (var hour = 0; hour < 24; hour++) {
      final count = hourCounts[hour] ?? 0;
      if (count > peakHourCount) {
        peakHour = hour;
        peakHourCount = count;
      }
    }

    final stateCounts = <String, int>{
      for (final label in hollowStates) label: 0,
    };
    for (var i = 0; i < hollowTimes.length; i++) {
      final t = hollowTimes[i];
      if (t.isBefore(start) || t.isAfter(now)) continue;
      final label = normalizeState(hollowStatesForEvents[i]);
      stateCounts[label] = (stateCounts[label] ?? 0) + 1;
    }

    return PersonalLogWindow(
      totalEvents: inWindow.length,
      peakDay: peakDay,
      peakHour: peakHour,
      stateCounts: Map<String, int>.unmodifiable(stateCounts),
    );
  }
}

class PersonalLogWindow {
  const PersonalLogWindow({
    required this.totalEvents,
    required this.peakDay,
    required this.peakHour,
    required this.stateCounts,
  });

  final int totalEvents;
  final DateTime? peakDay;
  final int? peakHour;
  final Map<String, int> stateCounts;

  String get peakDayLabel {
    final day = peakDay;
    if (day == null) return '—';
    final mm = day.month.toString().padLeft(2, '0');
    final dd = day.day.toString().padLeft(2, '0');
    return '${day.year}-$mm-$dd';
  }

  String get peakHourLabel {
    final hour = peakHour;
    if (hour == null) return '—';
    return '${hour.toString().padLeft(2, '0')}:00';
  }
}
