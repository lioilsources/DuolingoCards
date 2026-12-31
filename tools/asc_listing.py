#!/usr/bin/env python3
"""Push the listing in fastlane/metadata/ and store/listing_screenshots/ to
App Store Connect.

    python3 tools/asc_listing.py promo                 # promotional text, live version
    python3 tools/asc_listing.py version 2.3.4 --build 37   # create the next version
    python3 tools/asc_listing.py text                  # subtitle, keywords, description,
                                                       # what's new — version in prep
    python3 tools/asc_listing.py screenshots [ja ko]   # replace screenshot sets, version in prep

Every command prints what it would change and changes nothing until it is
re-run with --apply. Nothing here submits for review.

Needs the "ASO App Manager" key (the CI key is Developer-only and gets 403 on
every metadata write). The key is read from its file, never printed:

    ASC_KEY_ID=<key id>  ASC_ISSUER=<issuer uuid>  ASC_KEY_PATH=<.p8>

ASC_KEY_ID and ASC_ISSUER are required (they never live in this public repo);
ASC_KEY_PATH defaults to the key's usual place in the Distribution checkout.

`text` reads, per locale, fastlane/metadata/<locale>/:
    subtitle.txt       → appInfoLocalizations.subtitle
    keywords.txt       → appStoreVersionLocalizations.keywords
    description.txt    → appStoreVersionLocalizations.description
    release_notes.txt  → appStoreVersionLocalizations.whatsNew
A missing file leaves that field alone.

Only locales the listing already has are touched; this never creates a
localization.
"""
import base64
import hashlib
import json
import os
import pathlib
import subprocess
import sys
import time
import urllib.error
import urllib.request

from asc_status import der_to_raw

ROOT = pathlib.Path(__file__).resolve().parent.parent
META = ROOT / "fastlane" / "metadata"
SHOTS = ROOT / "store" / "listing_screenshots"
API = "https://api.appstoreconnect.apple.com/v1"
BUNDLE_ID = "com.ol1n.duolingoCards"

KEY_ID = os.environ.get("ASC_KEY_ID", "")
ISSUER = os.environ.get("ASC_ISSUER", "")
if not KEY_ID or not ISSUER:
    sys.exit("Set ASC_KEY_ID and ASC_ISSUER (ASO App Manager key).")
KEY_PATH = pathlib.Path(os.environ.get(
    "ASC_KEY_PATH",
    pathlib.Path.home() / "Dev/GitHub/Distribution/Apple/_Keys" / f"AuthKey_{KEY_ID}.p8"))

# Screenshot folder (the app's UI language) → the listing locales it serves.
LOCALES = {
    "en": ["en-GB", "en-US", "en-AU", "en-CA"], "cs": ["cs"], "ar": ["ar-SA"],
    "de": ["de-DE"], "el": ["el"], "es": ["es-ES", "es-MX"], "fr": ["fr-FR"],
    "he": ["he"], "hi": ["hi"], "id": ["id"], "ja": ["ja"], "ko": ["ko"],
    "pt-BR": ["pt-BR"], "pt-PT": ["pt-PT"], "ru": ["ru"], "tr": ["tr"],
    "vi": ["vi"], "zh-Hans": ["zh-Hans"], "zh-Hant": ["zh-Hant"],
}
# store/listing_screenshots/<lang>/<target> → App Store display type. The 6.3"
# slot would be scaled from 6.9" if left out; it is uploaded so the listing
# shows sharp shots on the most common phones too.
DISPLAY = {
    "iphone-6.9": "APP_IPHONE_67",
    "iphone-6.3": "APP_IPHONE_61",
    "ipad-13": "APP_IPAD_PRO_3GEN_129",
}
EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED",
            "METADATA_REJECTED", "INVALID_BINARY"}

_jwt = (0, "")


def token():
    global _jwt
    if time.time() < _jwt[0] - 60:
        return _jwt[1]
    b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b"=")
    now = int(time.time())
    head = b64(json.dumps({"alg": "ES256", "kid": KEY_ID, "typ": "JWT"}).encode())
    body = b64(json.dumps({"iss": ISSUER, "iat": now, "exp": now + 1200,
                           "aud": "appstoreconnect-v1"}).encode())
    signing_input = head + b"." + body
    der = subprocess.run(["openssl", "dgst", "-sha256", "-sign", str(KEY_PATH)],
                         input=signing_input, capture_output=True, check=True).stdout
    _jwt = (now + 1200, (signing_input + b"." + b64(der_to_raw(der))).decode())
    return _jwt[1]


def call(method, path, body=None):
    url = path if path.startswith("http") else f"{API}/{path}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": f"Bearer {token()}", "Content-Type": "application/json"})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                raw = r.read()
                return json.loads(raw) if raw else {}
        except urllib.error.HTTPError as e:
            raise SystemExit(f"{method} {path}: HTTP {e.code}\n{e.read().decode()[:600]}")
        except (urllib.error.URLError, OSError) as e:
            # Connection resets, not refusals: the request may be re-sent.
            if attempt == 4:
                raise
            print(f"    retry {method} {path} after {e}")
            time.sleep(5 * (attempt + 1))


def all_pages(path):
    out, url = [], path
    while url:
        page = call("GET", url)
        out += page["data"]
        url = page.get("links", {}).get("next")
    return out


def app_id():
    return call("GET", f"apps?filter[bundleId]={BUNDLE_ID}")["data"][0]["id"]


def versions(aid):
    return all_pages(f"apps/{aid}/appStoreVersions?filter[platform]=IOS&limit=20")


def version_in_prep(aid):
    for v in versions(aid):
        if v["attributes"]["appStoreState"] in EDITABLE:
            return v
    raise SystemExit("No iOS version in preparation. Create one first:\n"
                     "    python3 tools/asc_listing.py version <x.y.z> --build <n> --apply")


def live_version(aid):
    for v in versions(aid):
        if v["attributes"]["appStoreState"] == "READY_FOR_SALE":
            return v
    raise SystemExit("No live version")


def version_locs(vid):
    return {l["attributes"]["locale"]: l for l in
            all_pages(f"appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50")}


def read_meta(locale, name):
    path = META / locale / name
    return path.read_text().strip() if path.exists() else None


def patch_field(kind, obj, field, new, apply):
    old = obj["attributes"].get(field)
    if new is None or old == new:
        return 0
    loc = obj["attributes"]["locale"]
    print(f"{loc:<8} {field}\n    - {old}\n    + {new}")
    if apply:
        call("PATCH", f"{kind}/{obj['id']}", {"data": {
            "type": kind, "id": obj["id"], "attributes": {field: new}}})
    return 1


def cmd_promo(apply, _args):
    """Promotional text needs no review, so it goes on the live version — and on
    the one in preparation as well, or the next release would bring back the
    old text."""
    aid = app_id()
    targets = [live_version(aid)]
    try:
        targets.append(version_in_prep(aid))
    except SystemExit:
        pass
    n = 0
    for v in targets:
        print(f"── {v['attributes']['versionString']} ({v['attributes']['appStoreState']})")
        for loc, obj in sorted(version_locs(v["id"]).items()):
            n += patch_field("appStoreVersionLocalizations", obj, "promotionalText",
                             read_meta(loc, "promotional_text.txt"), apply)
    return n


def cmd_text(apply, _args):
    aid = app_id()
    v = version_in_prep(aid)
    n = 0
    for loc, obj in sorted(version_locs(v["id"]).items()):
        for field, name in (("keywords", "keywords.txt"),
                            ("description", "description.txt"),
                            ("whatsNew", "release_notes.txt")):
            n += patch_field("appStoreVersionLocalizations", obj, field,
                             read_meta(loc, name), apply)
    # The subtitle lives on the app info, which is editable only while a
    # version is in preparation (the live one is READY_FOR_SALE).
    infos = [i for i in call("GET", f"apps/{aid}/appInfos")["data"]
             if (i["attributes"].get("appStoreState") or i["attributes"].get("state"))
             not in ("READY_FOR_SALE", "READY_FOR_DISTRIBUTION")]
    if not infos:
        raise SystemExit("No editable app info (is a version in preparation?)")
    for obj in all_pages(f"appInfos/{infos[0]['id']}/appInfoLocalizations?limit=50"):
        n += patch_field("appInfoLocalizations", obj, "subtitle",
                         read_meta(obj["attributes"]["locale"], "subtitle.txt"), apply)
    return n


def cmd_version(apply, args):
    if not args:
        raise SystemExit("usage: asc_listing.py version <x.y.z> [--build <n>] [--apply]")
    vs, build = args[0], None
    if "--build" in args:
        build = args[args.index("--build") + 1]
    aid = app_id()
    for v in versions(aid):
        if v["attributes"]["versionString"] == vs:
            print(f"{vs} already exists ({v['attributes']['appStoreState']})")
            return 0
    rel = {"app": {"data": {"type": "apps", "id": aid}}}
    if build:
        b = call("GET", f"builds?filter[app]={aid}&filter[version]={build}"
                 f"&filter[preReleaseVersion.version]={vs}")["data"]
        if not b:
            raise SystemExit(f"build {vs} ({build}) not found")
        rel["build"] = {"data": {"type": "builds", "id": b[0]["id"]}}
    print(f"create iOS version {vs}" + (f" with build {build}" if build else ""))
    if apply:
        call("POST", "appStoreVersions", {"data": {
            "type": "appStoreVersions",
            "attributes": {"platform": "IOS", "versionString": vs},
            "relationships": rel}})
    return 1


def put_part(op, part, tries=5):
    """One upload part, retried: the asset host drops connections under load."""
    for attempt in range(tries):
        req = urllib.request.Request(op["url"], data=part, method=op["method"],
                                     headers={h["name"]: h["value"]
                                              for h in op["requestHeaders"]})
        try:
            urllib.request.urlopen(req, timeout=120).read()
            return
        except (urllib.error.URLError, OSError) as e:
            if attempt == tries - 1:
                raise
            print(f"    retry {attempt + 1} after {e}")
            time.sleep(5 * (attempt + 1))


def upload(set_id, path):
    data = path.read_bytes()
    r = call("POST", "appScreenshots", {"data": {
        "type": "appScreenshots",
        "attributes": {"fileName": path.name, "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {
            "data": {"type": "appScreenshotSets", "id": set_id}}}}})["data"]
    try:
        for op in r["attributes"]["uploadOperations"]:
            put_part(op, data[op["offset"]:op["offset"] + op["length"]])
    except Exception:
        # A reserved but never-committed screenshot sits in the set as a
        # failed upload; drop it so a re-run starts clean.
        call("DELETE", f"appScreenshots/{r['id']}")
        raise
    call("PATCH", f"appScreenshots/{r['id']}", {"data": {
        "type": "appScreenshots", "id": r["id"],
        "attributes": {"uploaded": True,
                       "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    return r["id"]


def cmd_screenshots(apply, args):
    """Replace every display type's set in each locale with the captioned shots.
    A set is emptied before the new files go in, so a re-run never doubles it."""
    langs = [a for a in args if a in LOCALES] or list(LOCALES)
    aid = app_id()
    v = version_in_prep(aid)
    locs = version_locs(v["id"])
    n = 0
    for lang in langs:
        for target, display in DISPLAY.items():
            files = sorted((SHOTS / lang / target).glob("*.png"))
            if not files:
                print(f"{lang}: no {target} shots, skipped")
                continue
            for loc in LOCALES[lang]:
                if loc not in locs:
                    print(f"{loc}: not in the listing, skipped")
                    continue
                sets = {s["attributes"]["screenshotDisplayType"]: s for s in all_pages(
                    f"appStoreVersionLocalizations/{locs[loc]['id']}/appScreenshotSets")}
                old = []
                if display in sets:
                    old = all_pages(f"appScreenshotSets/{sets[display]['id']}/appScreenshots")
                print(f"{loc:<8} {display:<22} {len(old)} → {len(files)}")
                n += 1
                if not apply:
                    continue
                if display in sets:
                    set_id = sets[display]["id"]
                else:
                    set_id = call("POST", "appScreenshotSets", {"data": {
                        "type": "appScreenshotSets",
                        "attributes": {"screenshotDisplayType": display},
                        "relationships": {"appStoreVersionLocalization": {"data": {
                            "type": "appStoreVersionLocalizations",
                            "id": locs[loc]["id"]}}}}})["data"]["id"]
                for shot in old:
                    call("DELETE", f"appScreenshots/{shot['id']}")
                ids = [upload(set_id, f) for f in files]
                # Upload order is not display order; pin it to the file names.
                call("PATCH", f"appScreenshotSets/{set_id}/relationships/appScreenshots",
                     {"data": [{"type": "appScreenshots", "id": i} for i in ids]})
    return n


def main():
    argv = sys.argv[1:]
    apply = "--apply" in argv
    argv = [a for a in argv if a != "--apply"]
    if not argv or argv[0] not in ("promo", "text", "version", "screenshots"):
        raise SystemExit(__doc__)
    n = globals()[f"cmd_{argv[0]}"](apply, argv[1:])
    print(f"\n{n} change(s) " + ("applied" if apply else "— dry run, add --apply"))


if __name__ == "__main__":
    main()
