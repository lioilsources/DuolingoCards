import 'package:duolingo_cards/screens/deck_store_screen.dart';
import 'package:duolingo_cards/services/deep_link_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
