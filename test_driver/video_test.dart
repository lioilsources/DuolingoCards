import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

/// Host side of the store videos (Prompts/06-VIDEO_HANDOFF.md): one take of
/// home → studying the dinosaurs deck → the store, where the new decks show
/// their styles. With `VIDEO_DECK=<slug>` (and the same `--dart-define`) it is
/// instead one deck's promo walk: home → studying that deck → its store
/// detail, switching through its styles and cards. `simctl recordVideo` runs for the whole walk into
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

    final videoDeck = Platform.environment['VIDEO_DECK'] ?? '';
    if (videoDeck.isNotEmpty) {
      final d = jsonDecode(await driver.requestData('deck:$videoDeck')) as Map;
      final title = d['title'] as String;
      final styles = (d['styles'] as Map).cast<String, String>();
      await driver.runUnsynchronized(() async {
        // The deck is first on home: no scroll, so the opening shot holds still.
        await hold(1.5);
        await tap(title);
        await driver.waitFor(find.byType('LanguageDeckStudyScreen'));
        await hold(1.8);
        for (final dir in [
          'right',
          'right',
          'left',
          'right',
          'right',
          'right',
        ]) {
          await driver.requestData('swipe:$dir');
          await hold(1.4);
        }
        await back();
        await hold(1);
        await driver.tap(find.byTooltip(t('store')));
        await driver.waitFor(find.byType('DeckCoverStrip'));
        await hold(1.2);
        // Search instead of scrolling the whole list: shorter, and it shows
        // the search.
        await driver.tap(find.byType('TextField'));
        await hold(0.4);
        await driver.enterText(title);
        await hold(1.5);
        // Search keeps catalog order, so a title that also turns up in other
        // decks' cards ("Transport") can sit below the fold, unbuilt.
        final shown = await driver.requestData('scrollto:$title');
        if (shown != 'ok') throw StateError('scrollto "$title": $shown');
        await hold(1);
        await tap(title);
        await hold(2);
        // The detail opens on the deck's preferred style; show the rest.
        final others = styles.keys.where((s) => s != d['first']).toList();
        for (final s in others) {
          await tap(styles[s]!);
          await hold(2.5);
        }
        for (var i = 0; i < (others.isEmpty ? 3 : 2); i++) {
          await tap(d['next'] as String);
          await hold(1.8);
        }
        await hold(1);
      });
      return;
    }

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
