import 'package:anxiety_anchor/data/public_surface_copy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('public copy makes no clinical efficacy or unrecoverable-erase claims', () {
    final blob = [
      PublicSurfaceCopy.instrumentFrame,
      PublicSurfaceCopy.vaultRetention,
      PublicSurfaceCopy.exportHandoff,
      PublicSurfaceCopy.notTodayDisclaimer,
    ].join('\n').toLowerCase();

    expect(blob.contains('stops rumination'), isFalse);
    expect(blob.contains('unrecoverable'), isFalse);
    expect(blob.contains('cures'), isFalse);
    expect(PublicSurfaceCopy.instrumentFrame, contains('structured circuit breaker'));
    expect(PublicSurfaceCopy.vaultRetention, contains('first 8 hours'));
    expect(PublicSurfaceCopy.vaultRetention, contains('retained for the local log'));
    expect(
      PublicSurfaceCopy.exportHandoff,
      'Exported files leave the local sandbox once shared.',
    );
    expect(PublicSurfaceCopy.notTodayDisclaimer, 'Templates only. Not legal advice.');
  });
}
