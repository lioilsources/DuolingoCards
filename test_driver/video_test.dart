import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

/// Host side of the store videos (Prompts/06-VIDEO_HANDOFF.md): one take of
/// home → studying the dinosaurs deck → the store, where the new decks show
/// their styles. `simctl recordVideo` runs for the whole walk into
/// `$VIDEO_OUT` (a .mov); ffmpeg cuts it into the store formats afterwards.
Future<void> main() async {
  final out = Platform.environment['VIDEO_OUT'] ?? 'build/video/raw.mov';
  final device = Platform.environment['SHOTS_DEVICE'] ?? 'booted';
  await Directory(File(out).parent.path).create(recursive: true);

  final driver = await FlutterDriver.connect();
  Process? rec;
  Future<void> hold(double s) =>
      Future<void>.delayed(Duration(milliseconds: (s * 1000).round()));

  try {
    await driver.waitFor(
      find.byType('DeckCoverTile'),
      timeout: const Duration(minutes: 3),
    );
    final s = jsonDecode(await driver.requestData('strings')) as Map;
    String t(String k) => s[k] as String;

    Future<void> tap(String text) async {
      await driver.waitFor(find.text(text));
      final r = await driver.requestData('tap:$text');
      if (r != 'ok') throw StateError('tap "$text": $r');
    }

    Future<void> back() => driver.requestData('back');

    Future<void> openFromStore(String title) async {
      // From the top: the deck may sit above where the last one left the list.
      await driver.scroll(
        find.byType('ListView'),
        0,
        30000,
        const Duration(milliseconds: 300),
      );
      await driver.scrollUntilVisible(
        find.byType('ListView'),
        find.text(title),
        dyScroll: -400,
      );
      await hold(0.6);
      await tap(title);
    }

    await hold(2);
    rec = await Process.start('xcrun', [
      'simctl',
      'io',
      device,
      'recordVideo',
      '--codec=h264',
      '--force',
      out,
    ]);
    await hold(1.5);

    await driver.runUnsynchronized(() async {
      await hold(2.5); // home, then down to the new dinosaurs deck
      await driver.scrollUntilVisible(
        find.byType('ReorderableListView'),
        find.text(t('dinos')),
        dyScroll: -160,
      );
      await hold(1.5);
      await tap(t('dinos'));
      await driver.waitFor(find.byType('LanguageDeckStudyScreen'));
      await hold(2);
      for (final dir in ['right', 'right', 'left', 'right', 'right']) {
        await driver.requestData('swipe:$dir');
        await hold(1.6);
      }
      await back();
      await hold(1.2);

      await driver.tap(find.byTooltip(t('store')));
      await driver.waitFor(find.byType('DeckCoverStrip'));
      await hold(2);
      await openFromStore(t('machines'));
      await hold(2);
      await tap(t('clay'));
      await hold(3.5);
      await back();
      await hold(1);
      await openFromStore(t('dinos'));
      await hold(2);
      await tap(t('lino'));
      await hold(3.5);
      await back();
      await hold(1.5);
    });
  } finally {
    if (rec != null) {
      rec.kill(ProcessSignal.sigint);
      await rec.exitCode;
      stdout.writeln('video $out');
    }
    await driver.close();
  }
}
