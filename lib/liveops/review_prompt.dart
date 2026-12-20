import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../telemetry/telemetry_dictionary.dart' show kAppVersion;

/// Lexify's numeric App Store id, for the write-a-review page.
const kAppStoreId = '6784602743';

/// The success moment: a study session with real work in it was finished.
const kSessionDone = 'session_done';

/// Rated cards that make a visit to a deck a finished session. Study has no
/// end of a set, so opening a deck and swiping twice must not count.
const kSessionDoneCards = 10;

/// Where Lexify may ask for a review: the iPhone and iPad app only.
///
/// **Never on Android.** There the target audience includes children under 13
/// (Google Play Families policy, as in `telemetryAllowedOn`), and ol1n_liveops
/// allows no automatic prompt in an app for children. The desktop builds come
/// from GitHub, not from a store with reviews.
bool reviewsAllowedOn(TargetPlatform platform, {bool web = kIsWeb}) =>
    !web && platform == TargetPlatform.iOS;

/// Whether settings offer "Rate the app".
bool rateRowVisible() => reviewsAllowedOn(defaultTargetPlatform);

/// The few local counters behind the review rules, in SharedPreferences.
class PrefsLiveOpsStore implements LiveOpsStore {
  const PrefsLiveOpsStore();
  @override
  Future<String?> read(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);
  @override
  Future<void> write(String key, String value) async =>
      (await SharedPreferences.getInstance()).setString(key, value);
  @override
  Future<void> remove(String key) async =>
      (await SharedPreferences.getInstance()).remove(key);
}

/// Passes on the three ol1n_liveops events that are in Lexify's dictionary and
/// privacy policy (docs/telemetry.md); anything else the package may report is
/// dropped here. Like all measuring, silent on Android, without a key and when
/// the learner switched statistics off.
void measureReviewPrompt(String event, Map<String, Object> props) {
  switch (event) {
    case 'core_action':
      Telemetry.track('core_action', props);
    case 'review_requested':
      Telemetry.track('review_requested', props);
    case 'store_review_link':
      Telemetry.track('store_review_link', props);
  }
}

/// Start the review rules, unless [platform] never asks: then every
/// `Ol1nLiveOps.*` call stays a no-op. The other parameters are for tests.
///
/// What it reports goes through [measureReviewPrompt].
Future<void> startReviewPrompt({
  TargetPlatform? platform,
  bool web = kIsWeb,
  LiveOpsStore store = const PrefsLiveOpsStore(),
  ReviewPlatform? reviewPlatform,
  DateTime Function()? clock,
  bool observeLifecycle = true,
}) async {
  if (!reviewsAllowedOn(platform ?? defaultTargetPlatform, web: web)) return;
  try {
    await Ol1nLiveOps.init(
      LiveOpsConfig(
        app: 'lexify',
        appVersion: kAppVersion,
        appStoreId: kAppStoreId,
        store: store,
        meter: measureReviewPrompt,
      ),
      platform: reviewPlatform,
      clock: clock,
      observeLifecycle: observeLifecycle,
    );
  } catch (_) {
    // Asking for a review never stops the app.
  }
}

/// The learner left a study session. With [kSessionDoneCards] rated it counts
/// as done; the prompt is considered only when at least half were known, so
/// it never follows a frustrating round.
void studySessionLeft({required int known, required int unknown}) {
  if (!Ol1nLiveOps.isReady || known + unknown < kSessionDoneCards) return;
  Ol1nLiveOps.coreAction(kSessionDone);
  if (known >= unknown) Ol1nLiveOps.review.happyMoment(kSessionDone);
}
