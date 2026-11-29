#!/usr/bin/env bash
# Store listing screenshots in every UI language (`make store-screenshots`).
#
# App Store Connect and Play show a locale's own screenshots only if it has
# some; otherwise they fall back to the primary (English) set, so a Japanese
# listing would show an English app. This runs the site-screenshots walk once
# per language, with the simulator switched to it, and lays each capture set out
# under a headline in that language (store/screenshot_captions.json),
# sized for both stores:
#
#   store/listing_screenshots/raw/<lang>/<scene>.png
#   store/listing_screenshots/<lang>/<target>/NN_<scene>.png
#
# <lang> is the app's language code (CFBundleLocalizations); store/README.md
# maps each to its App Store Connect and Play locale. Pass language codes to
# redo only some:  tools/store_screenshots.sh ja ko
set -uo pipefail

SIM="${SIM:-Lexify-Shots-iPhone}"
OUT="${OUT:-store/listing_screenshots}"
BUNDLE="${BUNDLE:-com.ol1n.duolingoCards}"

# lang code → AppleLocale (region only matters for number and date formats).
LOCALES=(
  en:en_US cs:cs_CZ ar:ar_SA de:de_DE el:el_GR es:es_ES fr:fr_FR he:he_IL
  hi:hi_IN id:id_ID ja:ja_JP ko:ko_KR pt-BR:pt_BR pt-PT:pt_PT ru:ru_RU
  tr:tr_TR vi:vi_VN zh-Hans:zh_CN zh-Hant:zh_TW
)

want=("$@")
picked() {
  [[ ${#want[@]} -eq 0 ]] && return 0
  local w; for w in "${want[@]}"; do [[ $w == "$1" ]] && return 0; done
  return 1
}

restore() {
  xcrun simctl spawn "$SIM" defaults delete -g AppleLanguages 2>/dev/null
  xcrun simctl spawn "$SIM" defaults delete -g AppleLocale 2>/dev/null
  xcrun simctl status_bar "$SIM" clear
}
trap restore EXIT

# Per language, not once: on a shared Mac the simulator can be shut down
# between runs, and a reboot drops the status bar override.
boot() {
  xcrun simctl bootstatus "$SIM" -b >/dev/null || return 1
  xcrun simctl status_bar "$SIM" override --time 9:41 \
    --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
}

failed=()
for entry in "${LOCALES[@]}"; do
  lang=${entry%%:*} locale=${entry#*:}
  picked "$lang" || continue
  echo "── $lang ──"
  raw="$OUT/raw/$lang"
  rm -rf "$raw" && mkdir -p "$raw"
  boot || { failed+=("$lang"); continue; }
  # A fresh install each time: decks activated by an earlier run (in another
  # L1) would otherwise still be on the home screen.
  xcrun simctl uninstall "$SIM" "$BUNDLE" 2>/dev/null
  xcrun simctl spawn "$SIM" defaults write -g AppleLanguages -array "$lang"
  xcrun simctl spawn "$SIM" defaults write -g AppleLocale "$locale"
  # Home and study use the paid dinosaurs deck: the fake store owns it and
  # prices every other deck.
  if SHOTS_DIR="$raw" SHOTS_DEVICE="$SIM" flutter drive \
      --dart-define=FAKE_STORE=dinosaurs \
      --driver=test_driver/site_app_test.dart \
      --target=test_driver/site_app.dart \
      -d "$SIM" \
    && python3 tools/appstore_shots.py --src "$raw" --out "$OUT/$lang" --captions "$lang"; then
    :
  else
    failed+=("$lang")
  fi
done

if [[ ${#failed[@]} -gt 0 ]]; then
  echo "failed: ${failed[*]}  (rerun: tools/store_screenshots.sh ${failed[*]})" >&2
  exit 1
fi
echo "done → $OUT/<lang>/<target>/"
