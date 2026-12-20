import 'dart:async';
import 'dart:io';

import 'package:duolingo_cards/l10n/app_localizations.dart';
import 'package:duolingo_cards/screens/deck_store_detail_screen.dart';
import 'package:duolingo_cards/screens/deck_store_screen.dart';
import 'package:duolingo_cards/services/deep_link_service.dart';
import 'package:duolingo_cards/services/entitlement_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('reads the deck slug', () {
    String? slug(String s) => DeepLinkService.deckSlug(Uri.parse(s));
    expect(slug('lexify://deck/dinosaurs'), 'dinosaurs');
    expect(slug('lexify://deck/animals-insects/'), 'animals-insects');
    for (final other in [
      'lexify://deck',
      'lexify://deck/a/b',
      'lexify://deck/..%2Fx',
      'lexify://other/dinosaurs',
      'https://deck/dinosaurs',
      '/deck/dinosaurs',
    ]) {
      expect(slug(other), isNull, reason: other);
    }
  });

  testWidgets('a link opens the store at the deck, over home', (tester) async {
    final links = DeepLinkService.instance..attach();
    addTearDown(() => WidgetsBinding.instance.removeObserver(links));
    await tester.pumpWidget(
      MaterialApp(navigatorKey: links.navigatorKey, home: const Text('home')),
    );

    Future<void> push(String location) async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'flutter/navigation',
        const JSONMethodCodec().encodeMethodCall(
          MethodCall('pushRouteInformation', {'location': location}),
        ),
        (_) {},
      );
    }

    await push('lexify://nothing');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('home'), findsOneWidget);

    await push('lexify://deck/dinosaurs');
    final navigator = links.navigatorKey.currentState!;
    expect(navigator.canPop(), isTrue);
    Route<void>? top;
    navigator.popUntil((route) {
      top ??= route as Route<void>;
      return true;
    });
    final page =
        (top! as MaterialPageRoute<void>).builder(tester.element(find.text('home')));
    expect((page as DeckStoreScreen).openSlug, 'dinosaurs');
    navigator.pop();
    await tester.pumpAndSettle();
  });

  testWidgets('a bundled deck opens without waiting for the store', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final docs = Directory.systemTemp.createTempSync('lexify_deep_link');
    addTearDown(() => docs.deleteSync(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => docs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    const tts = MethodChannel('flutter_tts');
    messenger.setMockMethodCallHandler(
      tts,
      (call) async => call.method == 'getLanguages' ? <Object?>[] : 1,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(tts, null));
    await tester.runAsync(() async {
      // Home has always started this by the time a link is handled. Tests have
      // no billing service, so connecting to it fails.
      unawaited(
        EntitlementService().initialize().onError<PlatformException>(
          (_, _) {},
        ),
      );
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DeckStoreScreen(openSlug: 'dinosaurs'),
        ),
      );
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byType(DeckStoreDetailScreen).evaluate().isNotEmpty) break;
      }
    });
    final page = tester.widget<DeckStoreDetailScreen>(
      find.byType(DeckStoreDetailScreen),
    );
    expect(page.deck.slug, 'dinosaurs');
  });
}
