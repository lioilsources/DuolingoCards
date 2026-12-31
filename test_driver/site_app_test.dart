import 'dart:convert';
import 'dart:io';

import 'package:flutter_driver/flutter_driver.dart';

/// Host side of `make site-screenshots`: walks the app through the six scenes
/// the olin.now page shows and captures each with `simctl`, status bar and all,
/// into `$SHOTS_DIR/<name>.png`.
Future<void> main() async {
  final dir = Platform.environment['SHOTS_DIR'] ?? 'build/site_screenshots';
  final device = Platform.environment['SHOTS_DEVICE'] ?? 'booted';
  await Directory(dir).create(recursive: true);

  final driver = await FlutterDriver.connect();
  const pause = Duration(seconds: 2);

  // `make site-screenshots-macos`: the same walk against the desktop build,
  // captured as the app's window (title bar included).
  final desktop = Platform.environment['SHOTS_MODE'] == 'desktop';
  final process = Platform.environment['SHOTS_PROCESS'] ?? 'Lexify';
  final size = Platform.environment['SHOTS_SIZE'] ?? '760, 1000';

  Future<String> window(String script) async {
    final r = await Process.run('osascript', [
      '-e',
      'tell application "System Events" to tell process "$process" to $script',
    ]);
    if (r.exitCode != 0) throw StateError('osascript: ${r.stderr}');
    return (r.stdout as String).trim();
  }

  String? id;
  Future<String> windowId() async {
    if (id != null) return id!;
    final r = await Process.run('swift', [
      'test_driver/window_id.swift',
      process,
    ]);
    if (r.exitCode != 0) throw StateError('no $process window on screen');
    return id = (r.stdout as String).trim();
  }

  Future<void> shot(String name) async {
    await Future<void>.delayed(pause);
    final ProcessResult r;
    if (desktop) {
      await window('set frontmost to true');
      await Future<void>.delayed(const Duration(milliseconds: 400));
      // By window id, not by rectangle: no shadow, and nothing of whatever
      // sits behind the rounded corners.
      r = await Process.run('screencapture', [
        '-x',
        '-o',
        '-l${await windowId()}',
        '$dir/$name.png',
      ]);
    } else {
      r = await Process.run('xcrun', [
        'simctl',
        'io',
        device,
        'screenshot',
        '$dir/$name.png',
      ]);
    }
    if (r.exitCode != 0) throw StateError('capture: ${r.stderr}');
    stdout.writeln('shot $name');
  }

  try {
    await driver.waitFor(
      find.byType('DeckCoverTile'),
      timeout: const Duration(minutes: 3),
    );
    if (desktop) {
      await window('set position of window 1 to {40, 40}');
      await window('set size of window 1 to {$size}');
    }
    final s = jsonDecode(await driver.requestData('strings')) as Map;
    String t(String k) => s[k] as String;

    // Taps on text go through the app, which dispatches the pointer events
    // itself (see 'tap:' in site_app.dart), once the widget is on screen.
    Future<void> tap(String text) async {
      await driver.waitFor(find.text(text));
      final r = await driver.requestData('tap:$text');
      if (r != 'ok') throw StateError('tap "$text": $r');
      await Future<void>.delayed(const Duration(seconds: 1));
    }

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
        dyScroll: -250,
      );
      await tap(title);
    }

    await shot('home');

    // Unsynchronized: in some UI languages (ja, hi, ko) a store screen never
    // stops scheduling frames, and a synchronized tap waits for that forever.
    // Finders still wait for their widget. goBack() pops on the app side (see
    // 'back' in site_app.dart) and lets the animation finish; shot() pauses.
    Future<void> goBack() async {
      await driver.requestData('back');
      await Future<void>.delayed(const Duration(seconds: 1));
    }

    await driver.runUnsynchronized(() async {
      await driver.tap(find.byTooltip(t('store')));
      await driver.waitFor(find.byType('DeckCoverStrip'));
      // The caption announces the new decks: bring them into view.
      // The lazy list may not have built the tile yet: step down until the
      // app finds it, then centre it.
      for (var i = 0; i < 20; i++) {
        if (await driver.requestData('show:${t('dinos')}') == 'ok') break;
        await driver.scroll(
          find.byType('ListView'),
          0,
          -600,
          const Duration(milliseconds: 200),
        );
      }
      await shot('shop');

      // Language pair: the "learning" menu open over a free deck's detail.
      await openFromStore(t('pets'));
      await tap(t('l2'));
      await shot('shop_languages');
      await tap(t('l2pick'));
      await goBack();

      // The free flags deck as the store offers it.
      await openFromStore(t('flags'));
      await shot('flags_deck');
      await goBack();

      // Style picker: a paid deck in its illustrated look.
      await openFromStore(t('machines'));
      await tap(t('clay'));
      await shot('akvarel_style');
      await goBack();
      await goBack();

      // Study: a card at rest, then mid-swipe with the heart showing.
      await driver.scrollUntilVisible(
        find.byType('ReorderableListView'),
        find.text(t('dinos')),
        dyScroll: -250,
      );
      await driver.requestData('pin');
      await tap(t('dinos'));
      await driver.waitFor(find.byType('LanguageDeckStudyScreen'));
      await shot('card');
      await driver.requestData('drag');
      await shot('card_like');
      await driver.requestData('release');

      // And a flag card in study.
      await goBack();
      await driver.requestData('unpin');
      await tap(t('flags'));
      await driver.waitFor(find.byType('LanguageDeckStudyScreen'));
      await shot('flags_card');
    });
  } finally {
    await driver.close();
  }
}
