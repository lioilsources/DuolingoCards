// Lexify's side of the review prompt: where it may run, what counts as a
// success, and that leaving a study session reports it. The rules themselves
// (days, limits per year) are tested in ol1n_liveops.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';
import 'package:ol1n_telemetry/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:duolingo_cards/l10n/app_localizations.dart';
import 'package:duolingo_cards/liveops/review_prompt.dart';
import 'package:duolingo_cards/models/language_deck.dart';
import 'package:duolingo_cards/screens/language_deck_study_screen.dart';
import 'package:duolingo_cards/screens/settings_screen.dart';
import 'package:duolingo_cards/telemetry/telemetry_dictionary.dart';
import 'package:duolingo_cards/telemetry/telemetry_setup.dart';
import 'package:duolingo_cards/widgets/card_stack.dart';

class _FakePlatform implements ReviewPlatform {
  int requests = 0;
  final storePages = <String?>[];
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<void> requestReview() async => requests++;
  @override
  Future<void> openStoreListing({String? appStoreId}) async =>
      storePages.add(appStoreId);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePlatform platform;
  late MemoryLiveOpsStore store;
  late DateTime now;

  setUp(() {
    platform = _FakePlatform();
    now = DateTime(2026, 12, 19, 12);
    final today = liveOpsDay(now);
    // A learner for whom only the success moment is missing.
    store = MemoryLiveOpsStore({
      LiveOpsReview.kInstallDay: '${today - 30}',
      LiveOpsReview.kActiveDays: '9',
      LiveOpsReview.kLastActiveDay: '$today',
      LiveOpsReview.kCoreActions: '9',
      LiveOpsReview.kVersion: kAppVersion,
      LiveOpsReview.kVersionDays: '5',
    });
  });
  tearDown(Ol1nLiveOps.resetForTest);

  Future<void> start(TargetPlatform p) async {
    await startReviewPrompt(
      platform: p,
      web: false,
      store: store,
      reviewPlatform: platform,
      clock: () => now,
      observeLifecycle: false,
    );
    now = now.add(const Duration(minutes: 5));
  }

  String? coreActions() => store.values[LiveOpsReview.kCoreActions];

  Widget app(Widget home) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      );

  test('only the store apps ask: iOS and Android', () async {
    for (final p in TargetPlatform.values) {
      expect(reviewsAllowedOn(p, web: false),
          p == TargetPlatform.iOS || p == TargetPlatform.android);
    }
    expect(reviewsAllowedOn(TargetPlatform.iOS, web: true), isFalse);
    expect(reviewsAllowedOn(TargetPlatform.android, web: true), isFalse);

    await start(TargetPlatform.macOS);
    expect(Ol1nLiveOps.isReady, isFalse);
    studySessionLeft(known: 20, unknown: 0);
    expect(coreActions(), '9');
  });

  testWidgets('a finished session on Android asks too', (tester) async {
    await start(TargetPlatform.android);
    studySessionLeft(known: 6, unknown: 4);
    await tester.pump(const Duration(seconds: 2));
    expect(coreActions(), '10');
    expect(platform.requests, 1);
  });

  testWidgets('a finished session asks for a review', (tester) async {
    await start(TargetPlatform.iOS);
    studySessionLeft(known: 6, unknown: 4);
    await tester.pump(const Duration(seconds: 2));
    expect(coreActions(), '10');
    expect(platform.requests, 1);
  });

  testWidgets('measuring: exactly the three events in the dictionary',
      (tester) async {
    addTearDown(Telemetry.resetForTest);
    await startTelemetry(
      platform: TargetPlatform.iOS,
      web: false,
      store: MemoryTelemetryStore(),
      prefsKeys: () => const [],
      sink: FakeSink(),
      startTimer: false,
      observeLifecycle: false,
    );
    await start(TargetPlatform.iOS);
    final before = Telemetry.debugQueue.length;
    studySessionLeft(known: 10, unknown: 0);
    await tester.pump(const Duration(seconds: 2));
    await Ol1nLiveOps.review.openStorePage();
    Ol1nLiveOps.paywallView(); // not in Lexify's dictionary: dropped
    expect(Telemetry.debugQueue.skip(before).map((e) => e.name),
        ['core_action', 'review_requested', 'store_review_link']);
  });

  testWidgets('a short session is not a success', (tester) async {
    await start(TargetPlatform.iOS);
    studySessionLeft(known: 9, unknown: 0);
    await tester.pump(const Duration(seconds: 2));
    expect(coreActions(), '9');
    expect(platform.requests, 0);
  });

  testWidgets('a frustrating session counts but does not ask', (tester) async {
    await start(TargetPlatform.iOS);
    studySessionLeft(known: 4, unknown: 6);
    await tester.pump(const Duration(seconds: 2));
    expect(coreActions(), '10');
    expect(platform.requests, 0);
  });

  testWidgets('leaving the study screen after ten known cards asks',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, (_) async => Directory.systemTemp.path);
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(paths, null));
    final deck = LanguageDeck.fromJson(
        jsonDecode(File('assets/decks/animals-pets.json').readAsStringSync())
            as Map<String, dynamic>);

    await start(TargetPlatform.iOS);
    await tester.pumpWidget(app(LanguageDeckStudyScreen(
        deck: deck, l1: 'en', l2: 'de', style: 'photo')));
    await tester.pump();
    await tester.pump();
    for (var i = 0; i < kSessionDoneCards; i++) {
      tester
          .widget<CardStack<LanguageCard>>(find.byType(CardStack<LanguageCard>))
          .onSwipe(SwipeDirection.right);
      await tester.pump();
    }
    // Nothing may come up over the cards.
    await tester.pump(const Duration(seconds: 3));
    expect(platform.requests, 0);

    await tester.pumpWidget(app(const SizedBox.shrink()));
    await tester.pump(const Duration(seconds: 2));
    expect(coreActions(), '10');
    expect(platform.requests, 1);
  });

  testWidgets('settings: the row opens the store page on iOS and Android',
      (tester) async {
    await start(TargetPlatform.iOS);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(settingsVisible(), isTrue);
    await tester.pumpWidget(app(const SettingsScreen()));
    await tester.tap(find.byKey(const ValueKey('rate-app')));
    expect(platform.storePages, [kAppStoreId]);
    expect(platform.requests, 0);

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(settingsVisible(), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app(const SettingsScreen()));
    expect(find.byKey(const ValueKey('rate-app')), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app(const SettingsScreen()));
    expect(find.byKey(const ValueKey('rate-app')), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
