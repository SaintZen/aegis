import 'package:anxiety_anchor/services/pdf_generator_service.dart';
import 'package:anxiety_anchor/services/personal_log_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('500 Hollow events across 6 months paginate without throwing', () async {
    const count = 520;
    final now = DateTime.utc(2026, 11, 5, 12);
    final timestamps = <DateTime>[];
    final contents = <String>[];
    final states = <String>[];
    for (var i = 0; i < count; i++) {
      timestamps.add(now.subtract(Duration(hours: i * 8)));
      contents.add('Hollow pulse $i - local stamp, unredacted.');
      states.add(PersonalLogSummary.hollowStates[i % 5]);
    }

    final bytes = await PdfGeneratorService.debugBuildHollowStressPdf(
      timestamps: timestamps,
      contents: contents,
      states: states,
      now: now,
    );
    expect(bytes.length, greaterThan(8000));

    final summary = PdfGeneratorService.debugSummarizeHollow(
      timestamps: timestamps,
      states: states,
      now: now,
    );
    expect(summary.totalEvents, greaterThan(0));
    expect(summary.totalEvents, lessThanOrEqualTo(count));
    final stateTotal =
        summary.stateCounts.values.fold<int>(0, (sum, n) => sum + n);
    expect(stateTotal, summary.totalEvents);
    for (final label in PersonalLogSummary.hollowStates) {
      expect(summary.stateCounts.containsKey(label), isTrue);
    }
  });
}
