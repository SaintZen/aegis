import 'package:anxiety_anchor/services/pdf_temp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 11, 29, 15, 30);

  test('only prefixed export PDFs older than maxAge are stale', () {
    expect(
      aegisExportPdfIsStale(
        fileName: 'aegis_export_log.pdf',
        lastModified: now.subtract(const Duration(hours: 2)),
        now: now,
      ),
      isTrue,
    );
    expect(
      aegisExportPdfIsStale(
        fileName: 'aegis_export_log.pdf',
        lastModified: now.subtract(const Duration(minutes: 5)),
        now: now,
      ),
      isFalse,
    );
    expect(
      aegisExportPdfIsStale(
        fileName: 'other_cache.bin',
        lastModified: now.subtract(const Duration(days: 2)),
        now: now,
      ),
      isFalse,
    );
  });
}
