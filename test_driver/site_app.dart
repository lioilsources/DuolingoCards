import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter/material.dart';
import 'package:flutter_driver/driver_extension.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:duolingo_cards/l10n/app_localizations.dart';
import 'package:duolingo_cards/main.dart';
import 'package:duolingo_cards/models/card_style.dart';
import 'package:duolingo_cards/services/deck_download_service.dart';
import 'package:duolingo_cards/services/entitlement_service.dart';
import 'package:duolingo_cards/services/iap_service.dart';
import 'package:duolingo_cards/services/language_deck_service.dart';
import 'package:duolingo_cards/theme/app_theme.dart';
import 'package:duolingo_cards/utils/language_names.dart';

/// App side of `make site-screenshots`: the real app, not a test binding (so
/// fonts, emoji and the status bar are what a phone shows), with the driver
/// extension on and a learner's home screen already set up.
///
/// Home shows the new dinosaurs deck and two free ones, each in a different
/// language pair and look.
/// The learner's own language is the device's, so a Czech run teaches from
/// Czech and an English one (the App Store listing) from English.
const _home = [
  ('dinosaurs', 'es', 'photo'),
  ('numbers-1-10', 'de', 'ink'),
  ('geo-flags', 'fr', 'flag'),
];

/// A per-deck promo video (`VIDEO_DECK=cars-iconic`) puts that deck first on
/// home, in [_videoStyle], so the walk can open and study it.
const _videoDeck = String.fromEnvironment('VIDEO_DECK');
const _videoStyle = String.fromEnvironment(
  'VIDEO_STYLE',
  defaultValue: 'photo',
);

/// The card the study shots show. The study screen draws at random, and the
/// draw once landed on the deck's darkest picture.
const _studyDeck = 'dinosaurs';
const _studyCard = 'dino.t_rex';
const _studyPrefs = 'card_priorities_$_studyDeck';

const _pointer = 4242;
Offset _dragAt = Offset.zero;

/// Tap the [Text] or [RichText] that reads [text], with real pointer events.
/// The driver's own tap pumps a frame after the gesture, and on some store
/// screens in Hindi that frame never came. The last match wins: an open menu
/// is later in the tree than the DropdownButton whose IndexedStack also lays
/// out every item.
Future<String> _tapText(String text) async {
  RenderBox? box;
  void visit(Element e) {
    final w = e.widget;
    final s = w is Text
        ? w.data ?? w.textSpan?.toPlainText()
        : w is RichText
        ? w.text.toPlainText()
        : null;
    final r = e.renderObject;
    if (s == text && r is RenderBox && r.hasSize && r.attached) {
      box = r;
    }
    e.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  if (box == null) return 'missing';
  final at = box!.localToGlobal(box!.size.center(Offset.zero));
  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(pointer: _pointer + 1, position: at),
  );
  await Future<void>.delayed(const Duration(milliseconds: 50));
  GestureBinding.instance.handlePointerEvent(
    PointerUpEvent(pointer: _pointer + 1, position: at),
  );
  return 'ok';
}

Future<String> _handle(String? message) async {
  final view = PlatformDispatcher.instance.views.first;
  if (message != null && message.startsWith('tap:')) {
    return _tapText(message.substring(4));
  }
  // Scroll the current route's list down until a Text reading [text] has
  // been built, then bring it into view. Done in-app: the store's cover
  // strips never settle, so a driver-side scroll waits for a quiet frame
  // forever.
  if (message != null && message.startsWith('scrollto:')) {
    final text = message.substring(9);
    Element? built() {
      Element? at;
      void visit(Element e) {
        final w = e.widget;
        if (at == null &&
            w is Text &&
            w.data == text &&
            (ModalRoute.of(e)?.isCurrent ?? false) &&
            Scrollable.maybeOf(e)?.axisDirection == AxisDirection.down) {
          at = e;
        }
        e.visitChildren(visit);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(visit);
      return at;
    }

    ScrollableState? list;
    void visitList(Element e) {
      if (list == null &&
          e is StatefulElement &&
          e.state is ScrollableState &&
          (e.state as ScrollableState).axisDirection == AxisDirection.down &&
          (ModalRoute.of(e)?.isCurrent ?? false)) {
        list = e.state as ScrollableState;
      }
      e.visitChildren(visitList);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visitList);
    for (var i = 0; i < 40 && built() == null && list != null; i++) {
      final p = list!.position;
      if (p.pixels >= p.maxScrollExtent) break;
      await p.animateTo(
        (p.pixels + 300).clamp(0, p.maxScrollExtent),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    final at = built();
    if (at == null) return 'missing';
    await Scrollable.ensureVisible(
      at,
      alignment: 0.3,
      duration: const Duration(milliseconds: 400),
    );
    return 'ok';
  }
  // Scroll the list holding [text] so it sits [alignment] down the viewport.
  if (message != null && message.startsWith('show:')) {
    final text = message.substring(5);
    BuildContext? at;
    void visit(Element e) {
      final w = e.widget;
      if (w is Text &&
          w.data == text &&
          (ModalRoute.of(e)?.isCurrent ?? false)) {
        at = e;
      }
      e.visitChildren(visit);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(visit);
    if (at == null) return 'missing';
    await Scrollable.ensureVisible(
      at!,
      alignment: 0.8,
      duration: const Duration(milliseconds: 400),
    );
    return 'ok';
  }
  // One deck's title and its offerable styles with their labels, for the
  // per-deck promo videos.
  if (message != null && message.startsWith('deck:')) {
    final locale = PlatformDispatcher.instance.locale;
    final l10n = lookupAppLocalizations(locale);
    final deck = await LanguageDeckService.instance.load(message.substring(5));
    return jsonEncode({
      'title': deck.title(locale.languageCode),
      'next': l10n.next,
      'first': deck.preferredStyle,
      'styles': {
        for (final s in deck.offerableStyles) s: CardStyle.labelOf(s, l10n),
      },
    });
  }
  switch (message) {
    // Everything the host needs to find widgets by their visible text.
    case 'strings':
      final locale = PlatformDispatcher.instance.locale;
      // The full device locale, so zh-Hant and pt-PT pick their own ARB.
      final l10n = lookupAppLocalizations(locale);
      final decks = LanguageDeckService.instance;
      Future<String> title(String slug) async =>
          (await decks.load(slug)).title(locale.languageCode);
      // The detail screen's default L2 is the deck's first language that is
      // not the device's (DeckStoreDetailScreen.initState) — Arabic, except on
      // an Arabic phone. The pick likewise must not be the learner's own.
      final ui = locale.languageCode;
      final pets = await decks.load('animals-pets');
      final l2 = pets.availableLanguages.firstWhere(
        (l) => l.split('-').first != ui,
      );
      return jsonEncode({
        'store': l10n.homeStoreTooltip,
        'clay': l10n.styleClaymation,
        'lino': l10n.styleLinocut,
        'pets': pets.title(ui),
        'flags': await title('geo-flags'),
        'weather': await title('weather'),
        'dinos': await title('dinosaurs'),
        'machines': await title('construction-machines'),
        'l2': langDisplayName(l2, l10n),
        'l2pick': langDisplayName(ui == 'ja' ? 'ko' : 'ja', l10n),
      });
    // Weight every other card of the study deck to zero, so the draw can only
    // return [_studyCard]. Done after the home shot — the tile's progress bar
    // reads the same numbers — and undone by 'unpin'.
    case 'pin':
      final deck = await LanguageDeckService.instance.load(_studyDeck);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _studyPrefs,
        jsonEncode({
          for (final c in deck.cards)
            c.priorityId: {'priority': c.priorityId == _studyCard ? 10 : 0},
        }),
      );
      return 'ok';
    case 'unpin':
      await (await SharedPreferences.getInstance()).remove(_studyPrefs);
      return 'ok';
    // Hold a card mid-swipe to the right, far enough for the heart to show.
    case 'drag':
      final size = view.physicalSize / view.devicePixelRatio;
      _dragAt = size.center(Offset.zero);
      GestureBinding.instance.handlePointerEvent(
        PointerDownEvent(pointer: _pointer, position: _dragAt),
      );
      for (var i = 0; i < 14; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 16));
        _dragAt += const Offset(8, 0);
        GestureBinding.instance.handlePointerEvent(
          PointerMoveEvent(
            pointer: _pointer,
            position: _dragAt,
            delta: const Offset(8, 0),
          ),
        );
      }
      return 'ok';
    // A whole swipe, for the videos: right = know, left = don't know.
    case 'swipe:right':
    case 'swipe:left':
      final size = view.physicalSize / view.devicePixelRatio;
      final step = Offset(message == 'swipe:right' ? 14 : -14, 0);
      var at = size.center(Offset.zero);
      GestureBinding.instance.handlePointerEvent(
        PointerDownEvent(pointer: _pointer + 2, position: at),
      );
      for (var i = 0; i < 18; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 16));
        at += step;
        GestureBinding.instance.handlePointerEvent(
          PointerMoveEvent(pointer: _pointer + 2, position: at, delta: step),
        );
      }
      GestureBinding.instance.handlePointerEvent(
        PointerUpEvent(pointer: _pointer + 2, position: at),
      );
      return 'ok';
    // Pop the top route the way a system back gesture would. The host used to
    // tap the BackButton, but in Hindi that tap never returned on the store's
    // deck detail; a pop needs no hit test and no settled frame.
    case 'back':
      await WidgetsBinding.instance.handlePopRoute();
      return 'ok';
    case 'release':
      GestureBinding.instance.handlePointerEvent(
        PointerUpEvent(pointer: _pointer, position: _dragAt),
      );
      return 'ok';
  }
  return 'unknown';
}

const _emoji = 'Lexify Screenshot Emoji';

/// The iOS 26.2 / 26.3 simulator runtimes cannot load their own colour-emoji
/// font, so every flag is drawn as a boxed question mark there (Apple forums
/// thread 817957; phones and the 26.4 simulator are fine). A simulator process
/// can read the Mac's files, so load the Mac's copy and put it at the end of
/// every text style's fallback list. Returns null where there is nothing to
/// work around.
Future<ThemeData?> _themeWithLentEmoji() async {
  final font = File('/System/Library/Fonts/Apple Color Emoji.ttc');
  if (!Platform.isIOS || !font.existsSync()) return null;
  final bytes = (await font.readAsBytes()).buffer.asByteData();
  await (FontLoader(_emoji)..addFont(Future.value(bytes))).load();

  TextStyle? lend(TextStyle? s) =>
      s?.copyWith(fontFamilyFallback: [...?s.fontFamilyFallback, _emoji]);
  TextTheme all(TextTheme t) => t.copyWith(
    displayLarge: lend(t.displayLarge),
    displayMedium: lend(t.displayMedium),
    displaySmall: lend(t.displaySmall),
    headlineLarge: lend(t.headlineLarge),
    headlineMedium: lend(t.headlineMedium),
    headlineSmall: lend(t.headlineSmall),
    titleLarge: lend(t.titleLarge),
    titleMedium: lend(t.titleMedium),
    titleSmall: lend(t.titleSmall),
    bodyLarge: lend(t.bodyLarge),
    bodyMedium: lend(t.bodyMedium),
    bodySmall: lend(t.bodySmall),
    labelLarge: lend(t.labelLarge),
    labelMedium: lend(t.labelMedium),
    labelSmall: lend(t.labelSmall),
  );
  final base = AppTheme.light();
  return base.copyWith(
    textTheme: all(base.textTheme),
    primaryTextTheme: all(base.primaryTextTheme),
  );
}

/// `--dart-define=FAKE_STORE=<n>`: prices come from [_DriverStore] instead of
/// StoreKit, with the first n paid decks already bought. For the App Review
/// screenshots of the All decks tiers, which the sandbox cannot load while
/// they lack a review screenshot.
const _fakeStore = String.fromEnvironment('FAKE_STORE');

class _DriverStore implements PurchaseBackend {
  _DriverStore(this.ownedDecks, [this.ownedSlugs = const []]);
  final int ownedDecks;

  /// Decks owned by name (`FAKE_STORE=dinosaurs`), so a paid deck can sit on
  /// home while every other deck still shows its price.
  final List<String> ownedSlugs;
  final Set<String> _owned = {};
  Set<String> _loaded = {};

  static const _tiers = {
    '': r'$4.99',
    '_s1': r'$3.99',
    '_s2': r'$2.99',
    '_s3': r'$1.99',
    '_s4': r'$0.99',
  };

  @override
  void Function(String sku, {required bool restored})? onProductOwned;
  @override
  void Function(String error)? onPurchaseError;
  @override
  void Function(String sku)? onPurchaseCanceled;
  @override
  bool get isAvailable => true;
  @override
  Future<void> initialize() async {}
  @override
  Set<String> get ownedSkus => Set.unmodifiable(_owned);

  @override
  Future<void> loadProducts(Set<String> skus) async {
    _loaded = skus;
    final decks = skus.where((s) => s.contains('.deck.')).toList()..sort();
    for (final sku in [
      ...decks.take(ownedDecks),
      ...decks.where(
        (d) => ownedSlugs.any(
          (slug) => d.endsWith('.${slug.replaceAll('-', '_')}'),
        ),
      ),
    ]) {
      if (_owned.add(sku)) onProductOwned?.call(sku, restored: true);
    }
  }

  @override
  String? localizedPrice(String sku) {
    if (!_loaded.contains(sku)) return null;
    final i = sku.indexOf('decks_all');
    return i < 0 ? r'$0.99' : _tiers[sku.substring(i + 'decks_all'.length)];
  }

  @override
  Future<bool> buy(String sku) async => false;
  @override
  Future<void> restorePurchases() async {}
}

Future<void> main() async {
  enableFlutterDriverExtension(handler: _handle);
  if (_fakeStore.isNotEmpty) {
    final n = int.tryParse(_fakeStore);
    EntitlementService.debugInstance = EntitlementService.withBackend(
      n != null ? _DriverStore(n) : _DriverStore(0, _fakeStore.split(',')),
    );
  }
  // The driver refuses commands until a root widget exists, and the setup
  // below downloads three decks first.
  runApp(const SizedBox.shrink());
  final theme = await _themeWithLentEmoji();
  final ent = EntitlementService();
  await ent.initialize();
  final l1 = PlatformDispatcher.instance.locale.languageCode;
  final home = _videoDeck.isEmpty
      ? _home
      : [
          (_videoDeck, 'es', _videoStyle),
          ..._home.where((h) => h.$1 != _videoDeck),
        ];
  for (final (slug, l2, style) in home) {
    await DeckDownloadService.instance.downloadDeck(slug, style);
    // Never a deck that teaches a language from itself.
    await ent.activate(slug, l1, l2 == l1 ? 'fr' : l2, style, tier: 0);
  }
  runApp(LexifyApp(theme: theme));
}
