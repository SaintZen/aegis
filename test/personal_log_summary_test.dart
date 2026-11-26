import 'package:anxiety_anchor/services/personal_log_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('legend names all five Hollow states in one line', () {
    for (final label in PersonalLogSummary.hollowStates) {
      expect(PersonalLogSummary.legendLine, contains(label));
    }
    expect(PersonalLogSummary.hollowStates, hasLength(5));
  });

  test('normalizeState maps unknown and empty to Unknown', () {
    expect(PersonalLogSummary.normalizeState(null), 'Unknown');
    expect(PersonalLogSummary.normalizeState(''), 'Unknown');
    expect(PersonalLogSummary.normalizeState('triggered'), 'Triggered');
    expect(PersonalLogSummary.normalizeState('OVERLOAD'), 'Overload');
  });

  test('30-day window counts, peak day/hour, and Hollow states are deterministic', () {
    final now = DateTime.utc(2026, 11, 5, 15);
    final timestamps = <DateTime>[
      DateTime.utc(2026, 10, 1, 9), // outside window
      DateTime.utc(2026, 11, 3, 8),
      DateTime.utc(2026, 11, 3, 8),
      DateTime.utc(2026, 11, 4, 14),
      DateTime.utc(2026, 11, 5, 8),
    ];
    final states = ['Implicit', 'Triggered', 'Triggered', 'Overload', 'Unknown'];
    final window = PersonalLogSummary.compute(
      now: now,
      eventTimes: timestamps,
      hollowTimes: timestamps,
      hollowStatesForEvents: states,
    );
    expect(window.totalEvents, 4);
    expect(window.peakDayLabel, '2026-11-03');
    expect(window.peakHourLabel, '08:00');
    expect(window.stateCounts['Implicit'], 0); // only the Oct 1 Implicit is out of window
    expect(window.stateCounts['Triggered'], 2);
    expect(window.stateCounts['Overload'], 1);
    expect(window.stateCounts['Vigilance'], 0);
    expect(window.stateCounts['Unknown'], 1);
  });

  test('peak-day ties break to the earliest calendar day', () {
    final now = DateTime.utc(2026, 6, 10, 12);
    final timestamps = [
      DateTime.utc(2026, 6, 2, 1),
      DateTime.utc(2026, 6, 8, 1),
    ];
    final window = PersonalLogSummary.compute(
      now: now,
      eventTimes: timestamps,
      hollowTimes: timestamps,
      hollowStatesForEvents: const ['Vigilance', 'Vigilance'],
    );
    expect(window.peakDayLabel, '2026-06-02');
  });
}
