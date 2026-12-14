import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

/// Host side of `make iap-review-shots`: the paid dinosaurs deck's store detail
/// with the All decks offer, captured as `$SHOTS_DIR/$SHOTS_NAME.png`. Run with
/// `--dart-define=FAKE_STORE=<owned decks>` (see site_app.dart): 0 shows the
/// full $4.99 tier, 2 the $2.99 tier with $4.99 struck through.
Future<void> main() async {
  final dir = Platform.environment['SHOTS_DIR'] ?? 'store/review_screenshots';
  final name = Platform.environment['SHOTS_NAME'] ?? 'decks_all';
  final device = Platform.environment['SHOTS_DEVICE'] ?? 'booted';
  final driver = await FlutterDriver.connect();
  try {
    await driver.waitFor(
      find.byType('DeckCoverTile'),
      timeout: const Duration(minutes: 3),
    );
    final s = jsonDecode(await driver.requestData('strings')) as Map;
    await driver.runUnsynchronized(() async {
      await driver.tap(find.byTooltip(s['store'] as String));
      await driver.waitFor(find.byType('DeckCoverStrip'));
      await driver.scrollUntilVisible(
        find.byType('ListView'),
        find.text(s['dinos'] as String),
        dyScroll: -250,
      );
      final r = await driver.requestData('tap:${s['dinos']}');
      if (r != 'ok') throw StateError('tap: $r');
      await Future<void>.delayed(const Duration(seconds: 3));
      final shot = await Process.run('xcrun', [
        'simctl',
        'io',
        device,
        'screenshot',
        '$dir/$name.png',
      ]);
      if (shot.exitCode != 0) throw StateError('capture: ${shot.stderr}');
      stdout.writeln('shot $name');
    });
  } finally {
    await driver.close();
  }
}
