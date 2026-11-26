import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// App-private cache write for PDF bytes. Never Downloads / external.
/// [use] runs against the temp file; the file is deleted immediately after.
Future<T> withPrivatePdfTemp<T>({
  required List<int> bytes,
  required String fileName,
  required Future<T> Function(File file) use,
}) async {
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$fileName');
  try {
    await file.writeAsBytes(bytes, flush: true);
    return await use(file);
  } finally {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Residue purge is best-effort. Cache eviction still owns the file.
    }
  }
}

/// Deletes a leftover PDF in app-private cache after share / print.
Future<void> purgePrivatePdf(File? file) async {
  if (file == null) return;
  try {
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {}
}
