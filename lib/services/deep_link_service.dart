import 'package:flutter/material.dart';

import '../screens/deck_store_screen.dart';

/// Opens the deck a `lexify://deck/<slug>` link names. App Store In-App Events
/// use it (see `ios/Runner/Info.plist`).
///
/// Flutter hands every incoming link to the binding observers in the order they
/// registered. [attach] has to run before `runApp`, so this one answers before
/// `WidgetsApp` tries to push the link as a named route, which the app has none of.
class DeepLinkService with WidgetsBindingObserver {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  static const String scheme = 'lexify';

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void attach() {
    WidgetsFlutterBinding.ensureInitialized().addObserver(this);
  }

  /// Deck slug in a `lexify://deck/<slug>` link, or null for any other link.
  static String? deckSlug(Uri uri) {
    if (uri.scheme != scheme || uri.host != 'deck') return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 1) return null;
    return RegExp(r'^[a-z0-9-]+$').hasMatch(segments.single)
        ? segments.single
        : null;
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final uri = routeInformation.uri;
    if (uri.scheme != scheme) return false;
    final slug = deckSlug(uri);
    // A link we do not understand still opened the app; leave it where it is.
    if (slug == null) return true;
    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      _open(navigator, slug);
    } else {
      // Cold start: the link can arrive before the first frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final navigator = navigatorKey.currentState;
        if (navigator != null) _open(navigator, slug);
      });
    }
    return true;
  }

  /// The store goes under the deck, so going back leads through it to home.
  void _open(NavigatorState navigator, String slug) {
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/store'),
        builder: (_) => DeckStoreScreen(openSlug: slug),
      ),
    );
  }
}
