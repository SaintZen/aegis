import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec and Gradle carry no Firebase Analytics or Crashlytics', () {
    final pubspec = File('pubspec.yaml').readAsStringSync().toLowerCase();
    expect(pubspec.contains('firebase'), isFalse);
    expect(pubspec.contains('crashlytics'), isFalse);
    expect(pubspec.contains('google_fonts'), isFalse);

    for (final path in [
      'android/settings.gradle.kts',
      'android/build.gradle.kts',
      'android/app/build.gradle.kts',
    ]) {
      final gradle = File(path).readAsStringSync().toLowerCase();
      expect(gradle.contains('firebase'), isFalse, reason: path);
      expect(gradle.contains('crashlytics'), isFalse, reason: path);
      expect(gradle.contains('google-services'), isFalse, reason: path);
      expect(gradle.contains('com.google.gms'), isFalse, reason: path);
    }
  });

  test('personal log source does not add a self-generated SHA-256', () {
    final pdf = File('lib/services/pdf_generator_service.dart').readAsStringSync();
    expect(pdf.toLowerCase().contains('sha-256'), isFalse);
    expect(pdf.toLowerCase().contains('sha256'), isFalse);
    expect(pdf, contains('CONTEMPORANEOUS PERSONAL LOG'));
    expect(pdf, contains('Not a clinical instrument'));
    expect(pdf, contains('30-DAY WINDOW'));
    final legend = File('lib/services/personal_log_summary.dart').readAsStringSync();
    expect(legend, contains('LEGEND:'));
    expect(legend, contains('Implicit'));
    expect(legend, contains('Triggered'));
    expect(legend, contains('Overload'));
    expect(legend, contains('Vigilance'));
    expect(legend, contains('Unknown'));
  });

  test('release manifest does not request Advertising ID', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('com.google.android.gms.permission.AD_ID'));
    expect(manifest, contains('tools:node="remove"'));
    expect(
      manifest.contains('android.permission.INTERNET'),
      isFalse,
      reason: 'Release manifest must not declare INTERNET; debug/profile may.',
    );
  });

  test('lockfile has no ad or analytics SDKs', () {
    final lock = File('pubspec.lock').readAsStringSync().toLowerCase();
    for (final banned in [
      'google_mobile_ads',
      'firebase_analytics',
      'firebase_crashlytics',
      'facebook_app_events',
      'advertising_id',
    ]) {
      expect(lock.contains(banned), isFalse, reason: banned);
    }
  });
}
