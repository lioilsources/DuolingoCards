#!/usr/bin/env bash
# One promo walk per deck on the booted iPhone simulator (English UI):
# home → studying the deck → its store detail, through its styles and cards.
# Raw takes land in build/video/<slug>.mov; tools/deck_video_cut.py makes the
# Shorts. Usage: tools/deck_videos.sh cars-iconic construction-machines:claymation
# (`slug[:home-style]`, the style it is studied in; photo by default).
set -u
cd "$(dirname "$0")/.."
SIM=${SIM:-$(xcrun simctl list devices booted -j | python3 -c "import json,sys;print([d['udid'] for v in json.load(sys.stdin)['devices'].values() for d in v][0])")}
BUNDLE=com.ol1n.duolingoCards
mkdir -p build/video
xcrun simctl status_bar "$SIM" override --time 9:41 \
  --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
trap 'xcrun simctl status_bar "$SIM" clear' EXIT
xcrun simctl spawn "$SIM" defaults write -g AppleLanguages -array en
xcrun simctl spawn "$SIM" defaults write -g AppleLocale en_US

failed=()
for entry in "$@"; do
  slug=${entry%%:*} style=photo
  [[ $entry == *:* ]] && style=${entry#*:}
  echo "── $slug ($style) ──"
  xcrun simctl uninstall "$SIM" "$BUNDLE" 2>/dev/null
  VIDEO_OUT="build/video/$slug.mov" VIDEO_DECK="$slug" VIDEO_STYLE="$style" \
  SHOTS_DEVICE="$SIM" flutter drive \
    --dart-define=FAKE_STORE="$slug" \
    --dart-define=VIDEO_DECK="$slug" \
    --dart-define=VIDEO_STYLE="$style" \
    --driver=test_driver/video_test.dart \
    --target=test_driver/site_app.dart \
    -d "$SIM" || failed+=("$slug")
done
[[ ${#failed[@]} -eq 0 ]] || { echo "failed: ${failed[*]}" >&2; exit 1; }
