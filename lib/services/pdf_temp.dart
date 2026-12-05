import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// App-private cache prefix for export PDFs. Never Downloads / external.
const String kAegisExportPdfPrefix = 'aegis_export_';

/// Share-sheet receivers (Gmail, Files, local viewers) can still be
/// reading the FileProvider URI after [Share.shareXFiles] returns.
/// Immediate delete races that read. Sweep stale files on next launch.
const Duration kAegisExportPdfMaxAge = Duration(hours: 1);

bool aegisExportPdfIsStale({
  required String fileName,
  required DateTime lastModified,
  required DateTime now,
  Duration maxAge = kAegisExportPdfMaxAge,
}) {
  if (!fileName.startsWith(kAegisExportPdfPrefix)) return false;
  if (!fileName.toLowerCase().endsWith('.pdf')) return false;
  return !lastModified.isAfter(now.subtract(maxAge));
}

/// Writes PDF bytes to app-private cache. Caller must not delete the
/// file in the same turn as a share/print handoff.
Future<File> writeAegisExportPdf({
  required List<int> bytes,
  required String fileName,
}) async {
  final safeName = fileName.startsWith(kAegisExportPdfPrefix)
      ? fileName
      : '$kAegisExportPdfPrefix$fileName';
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$safeName');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

/// Writes PDF bytes, runs [use], then leaves the file for the stale sweep.
/// Does not delete in [finally] — that races Android's share sheet.
Future<T> withPrivatePdfTemp<T>({
  required List<int> bytes,
  required String fileName,
  required Future<T> Function(File file) use,
}) async {
  final file = await writeAegisExportPdf(bytes: bytes, fileName: fileName);
  return use(file);
}

/// Drops leftover export PDFs older than [maxAge] from app-private cache.
Future<void> sweepStaleAegisExportPdfs({
  Duration maxAge = kAegisExportPdfMaxAge,
  DateTime? now,
}) async {
  final directory = await getTemporaryDirectory();
  if (!await directory.exists()) return;
  final clock = now ?? DateTime.now();
  await for (final entity in directory.list(followLinks: false)) {
    if (entity is! File) continue;
    final name = entity.uri.pathSegments.isEmpty
        ? entity.path.split('/').last
        : entity.uri.pathSegments.last;
    DateTime modified;
    try {
      modified = await entity.lastModified();
    } catch (_) {
      continue;
    }
    if (!aegisExportPdfIsStale(
      fileName: name,
      lastModified: modified,
      now: clock,
      maxAge: maxAge,
    )) {
      continue;
    }
    try {
      await entity.delete();
    } catch (_) {}
  }
}
