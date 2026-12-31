#!/usr/bin/env python3
"""Attach a build to the version in preparation, queue in-app purchases with
it, and submit the lot for App Review.

    python3 tools/asc_submit.py 2.4.0 --build 38 --iap <productId> ...           # dry run
    python3 tools/asc_submit.py 2.4.0 --build 38 --iap <productId> ... --apply   # do it

An in-app purchase that has never been approved can only go to review together
with an app version; `inAppPurchaseSubmissions` queues it for the next one.
Uses the same App Manager key as asc_listing.py.

Before submitting it also writes fastlane/metadata/<locale>/promotional_text.txt
onto the version. A new version starts from whatever text the version in
preparation had, so without this every release put back the old promo text
(2.4.1 and 2.5.0 both shipped without the Dinosaurs line).
"""
import sys

from asc_listing import app_id, call, patch_field, read_meta, version_locs, versions


def main(argv):
    apply = "--apply" in argv
    vs = argv[0]
    build = argv[argv.index("--build") + 1]
    iaps = []
    if "--iap" in argv:
        for a in argv[argv.index("--iap") + 1:]:
            if a.startswith("--"):
                break
            iaps.append(a)

    aid = app_id()
    ver = next((v for v in versions(aid) if v["attributes"]["versionString"] == vs), None)
    if not ver:
        raise SystemExit(f"no version {vs}; create it with asc_listing.py version")
    print(f"version {vs}: {ver['attributes']['appStoreState']}")

    b = call("GET", f"builds?filter[app]={aid}&filter[version]={build}"
             f"&filter[preReleaseVersion.version]={vs}")["data"]
    if not b or b[0]["attributes"]["processingState"] != "VALID":
        raise SystemExit(f"build {vs} ({build}) missing or not processed")
    print(f"attach build {build}")
    if apply:
        call("PATCH", f"appStoreVersions/{ver['id']}/relationships/build",
             {"data": {"type": "builds", "id": b[0]["id"]}})

    # Promotional text from the repo, so whoever releases cannot revert it.
    n = sum(patch_field("appStoreVersionLocalizations", obj, "promotionalText",
                        read_meta(loc, "promotional_text.txt"), apply)
            for loc, obj in sorted(version_locs(ver["id"]).items()))
    print(f"promotional text: {n} locale(s) to update")

    products = {}
    url = f"apps/{aid}/inAppPurchasesV2?limit=200"
    while url:
        r = call("GET", url)
        for p in r["data"]:
            products[p["attributes"]["productId"]] = p
        nxt = r.get("links", {}).get("next")
        url = nxt.split("/v1/", 1)[1] if nxt else None
    for pid in iaps:
        p = products.get(pid)
        if not p:
            raise SystemExit(f"no in-app purchase {pid}")
        state = p["attributes"]["state"]
        print(f"queue {pid} ({state})")
        if apply and state == "READY_TO_SUBMIT":
            call("POST", "inAppPurchaseSubmissions", {"data": {
                "type": "inAppPurchaseSubmissions",
                "relationships": {"inAppPurchaseV2": {
                    "data": {"type": "inAppPurchases", "id": p["id"]}}}}})

    print(f"submit {vs} for review")
    if apply:
        sub = call("POST", "reviewSubmissions", {"data": {
            "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
            "relationships": {"app": {"data": {"type": "apps", "id": aid}}}}})["data"]
        call("POST", "reviewSubmissionItems", {"data": {
            "type": "reviewSubmissionItems",
            "relationships": {
                "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub["id"]}},
                "appStoreVersion": {"data": {"type": "appStoreVersions", "id": ver["id"]}}}}})
        call("PATCH", f"reviewSubmissions/{sub['id']}", {"data": {
            "type": "reviewSubmissions", "id": sub["id"], "attributes": {"submitted": True}}})
        print("SUBMITTED")
    else:
        print("dry run, add --apply")


if __name__ == "__main__":
    main(sys.argv[1:])
