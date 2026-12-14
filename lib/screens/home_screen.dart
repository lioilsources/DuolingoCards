import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:path_provider/path_provider.dart';
import '../l10n/app_localizations.dart';
import '../models/language_deck.dart';
import '../models/deck_entitlement.dart';
import '../services/deck_download_service.dart';
import '../services/entitlement_service.dart';
import '../services/home_order_service.dart';
import '../services/language_deck_service.dart';
import '../services/priority_service.dart';
import '../telemetry/telemetry_dictionary.dart';
import '../telemetry/telemetry_setup.dart';
import '../utils/bundled_images.dart';
import '../widgets/deck_cover_tile.dart';
import 'deck_store_screen.dart';
import 'language_deck_study_screen.dart';
import 'settings_screen.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

typedef _LangTile = ({
  LanguageDeck deck,
  String l1,
  String l2,
  String style,
  DeckEntitlement entitlement,
  PriorityStats? stats,
  List<LanguageCard> coverCards,
});

/// Seed for the cover's tie-break shuffle: stable through the day for one
/// tile, different between tiles and between days. Not String.hashCode,
/// which Dart does not promise to keep across runs.
int _coverSeed(String key, DateTime day) {
  var h = day.year * 10000 + day.month * 100 + day.day;
  for (final c in key.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}

class _HomeScreenState extends State<HomeScreen> {
  final PriorityService _priorityService = PriorityService();
  final EntitlementService _entitlements = EntitlementService();
  final LanguageDeckService _langDeckService = LanguageDeckService.instance;
  final HomeOrderService _order = HomeOrderService();

  List<_LangTile> _langTiles = [];
  bool _isLoading = true;
  String? _docsDir;

  /// Home decks whose pictures are being fetched right now, and every one
  /// tried this session — a failed download is retried on the next launch,
  /// not in a loop.
  final Set<String> _fetching = {};
  final Set<String> _attempted = {};

  /// Guards [_offerFreeDecks] against the reload its own activations trigger.
  bool _offering = false;
  final Set<String> _offerFetched = {};

  @override
  void initState() {
    super.initState();
    _entitlements.addListener(_onEntitlementsChanged);
    _loadDecks();
  }

  @override
  void dispose() {
    _entitlements.removeListener(_onEntitlementsChanged);
    super.dispose();
  }

  void _onEntitlementsChanged() {
    if (!_isLoading) _loadDecks();
  }

  /// True when deck images are in docsDir (downloaded) or fully bundled in assets.
  Future<bool> _imagesReady(LanguageDeck deck, String style) async {
    if (await DeckDownloadService.instance.isImagesDownloaded(
      deck.slug,
      style,
    )) {
      return true;
    }
    return isFullyBundled(deck, style);
  }

  /// [quiet] keeps the current tiles on screen while reloading (after a study
  /// session the covers and progress change, but a spinner would flash).
  Future<void> _loadDecks({bool quiet = false}) async {
    if (!quiet) setState(() => _isLoading = true);

    try {
      await _entitlements.initialize();
      if (_entitlements.unofferedFreeSlugs.isNotEmpty) await _offerFreeDecks();
      _docsDir ??= await getApplicationDocumentsDirectory()
          .then((d) => d.path)
          .catchError((Object _) => '');
      final today = DateTime.now();

      final owned = _entitlements.ownedEntitlements;
      final stats = <String, PriorityStats>{};

      final rawTiles = await Future.wait(
        owned.map((e) async {
          try {
            if (!await _langDeckService.isAvailableLocally(e.deckSlug)) {
              return null;
            }
            final deck = await _langDeckService.load(e.deckSlug);
            // download-before-show: only show when images are accessible.
            // A style the deck has since dropped (2.4.0 replaced most) still
            // works if its pictures were downloaded; a free deck's old
            // bundled default is gone from the binary, so it moves to the
            // deck's current default rather than vanishing from home.
            var style = e.style;
            if (!await _imagesReady(deck, style)) {
              if (deck.styles.contains(style) ||
                  !await _imagesReady(deck, deck.preferredStyle)) {
                return null;
              }
              style = deck.preferredStyle;
            }
            await _priorityService.loadPriorities(e.deckSlug, deck.cards);
            stats[e.deckSlug] = _priorityService.getStats(deck.cards);
            return (
                  deck: deck,
                  l1: e.sourceLang,
                  l2: e.targetLang,
                  style: style,
                  entitlement: e,
                  stats: stats[e.deckSlug],
                  coverCards: PriorityService.leastKnown(
                    deck.cards,
                    3,
                    seed: _coverSeed(e.storageKey, today),
                  ),
                )
                as _LangTile?;
          } catch (_) {
            return null;
          }
        }),
      );

      // A deck on home without its pictures (the free decks on first launch,
      // or a download cut short) is fetched in the background; its tile
      // appears when it is done.
      _fetchMissing([
        for (var i = 0; i < owned.length; i++)
          if (rawTiles[i] == null) owned[i],
      ]);

      final langTiles = HomeOrderService.apply(
        rawTiles.whereType<_LangTile>().toList(),
        await _order.load(),
        (t) => t.entitlement.storageKey,
      );

      if (!mounted) return;
      setState(() {
        _langTiles = langTiles;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Put every free deck the learner has not been offered yet on home: all of
  /// them on a first launch, so it opens on something to learn instead of an
  /// empty screen; later, only decks the catalog has since made free.
  ///
  /// A deck is marked offered once it lands on home, so removing it is final.
  /// One that cannot be loaded yet (a remote-only deck whose deck.json did not
  /// download) stays unoffered and is tried again on the next load.
  Future<void> _offerFreeDecks() async {
    if (_offering) return;
    _offering = true;
    try {
      final deviceLang =
          SchedulerBinding.instance.platformDispatcher.locale.languageCode;
      for (final slug in _entitlements.unofferedFreeSlugs) {
        try {
          if (!await _langDeckService.isAvailableLocally(slug)) {
            // One network try per session; the next launch tries again.
            if (!_offerFetched.add(slug)) continue;
            if (!await DeckDownloadService.instance.downloadDeckJson(slug)) {
              continue;
            }
            _langDeckService.invalidateCache(slug);
          }
          final deck = await _langDeckService.load(slug);
          final style = deck.preferredStyle;
          if (style.isEmpty) continue;
          final (l1, l2) = EntitlementService.defaultPair(
            deck.availableLanguages,
            deviceLang,
          );
          if (await _entitlements.activate(
            slug,
            l1,
            l2,
            style,
            tier: deck.tier,
          )) {
            await _entitlements.markFreeDeckOffered(slug);
          }
        } catch (_) {
          // A free deck that fails to load is skipped, not fatal.
        }
      }
    } finally {
      _offering = false;
    }
  }

  /// Download [missing] one at a time, so the first deck shows up as soon as
  /// it is ready rather than after all of them.
  Future<void> _fetchMissing(List<DeckEntitlement> missing) async {
    final todo = [
      for (final e in missing)
        if (_attempted.add(e.storageKey)) e,
    ];
    if (todo.isEmpty || !mounted) return;
    setState(() => _fetching.addAll(todo.map((e) => e.storageKey)));
    for (final e in todo) {
      final flow = Telemetry.flow('download', {
        'deck': telemetryDeck(e.deckSlug),
        'style': telemetryStyle(e.style),
        'from': 'home',
      });
      final ok = await DeckDownloadService.instance.downloadDeck(
        e.deckSlug,
        e.style,
      );
      flow.end(ok ? 'ok' : 'error');
      if (ok) _langDeckService.invalidateCache(e.deckSlug);
      if (!mounted) return;
      setState(() => _fetching.remove(e.storageKey));
      if (ok) await _loadDecks(quiet: true);
    }
  }

  void _reorder(int oldIndex, int newIndex) {
    Telemetry.feature('reorder');
    setState(() {
      // onReorder reports the index before the dragged tile is removed.
      if (newIndex > oldIndex) newIndex--;
      final tile = _langTiles.removeAt(oldIndex);
      _langTiles.insert(newIndex, tile);
    });
    _order.save([for (final t in _langTiles) t.entitlement.storageKey]);
  }

  Future<void> _openLangDeck(_LangTile tile) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: '/study'),
        builder: (context) => LanguageDeckStudyScreen(
          deck: tile.deck,
          l1: tile.l1,
          l2: tile.l2,
          style: tile.style,
        ),
      ),
    );
    // Studying moves cards between known/unknown: refresh cover and progress.
    if (mounted) _loadDecks(quiet: true);
  }

  void _openStore() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(
          settings: const RouteSettings(name: '/store'),
          builder: (context) => const DeckStoreScreen(),
        ));
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: '/settings'),
      builder: (context) => const SettingsScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(l10n.appTitle),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: _openStore,
            tooltip: l10n.homeStoreTooltip,
          ),
          // The only setting is the statistics switch, so the entry exists
          // only where measuring can run (never on Android, never without
          // a key).
          if (telemetryToggleVisible())
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: _openSettings,
              tooltip: l10n.settingsTitle,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildDeckList(),
    );
  }

  Widget _buildDeckList() {
    final l10n = AppLocalizations.of(context);
    if (_langTiles.isEmpty && _fetching.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.homeDownloadingDecks,
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    if (_langTiles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_books_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeEmptyTitle,
              style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _openStore,
              child: Text(l10n.homeBrowseStore),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDecks,
      // Long press picks a deck up on every platform (no drag handles), so
      // the learner can put their favourite on top.
      child: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        buildDefaultDragHandles: false,
        itemCount: _langTiles.length,
        // onReorderItem replaces this from Flutter 3.44, but CI and the
        // desktop releases are pinned to 3.41, which only has onReorder.
        // ignore: deprecated_member_use
        onReorder: _reorder,
        onReorderStart: (_) => HapticFeedback.mediumImpact(),
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => Transform.scale(
            scale: 1 + 0.03 * Curves.easeOut.transform(animation.value),
            child: child,
          ),
          child: Material(color: Colors.transparent, child: child),
        ),
        footer: _langTiles.length > 1
            ? Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.homeReorderHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              )
            : null,
        itemBuilder: (context, i) {
          final tile = _langTiles[i];
          return ReorderableDelayedDragStartListener(
            key: ValueKey(tile.entitlement.storageKey),
            index: i,
            child: DeckCoverTile(
              deck: tile.deck,
              l1: tile.l1,
              l2: tile.l2,
              style: tile.style,
              stats: tile.stats,
              coverCards: tile.coverCards,
              docsDir: _docsDir == '' ? null : _docsDir,
              isFree: tile.deck.tier == 0,
              onTap: () => _openLangDeck(tile),
            ),
          );
        },
      ),
    );
  }
}
