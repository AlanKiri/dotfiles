---
name: ipa-search
description: Search the IPA libraries listed in IPAlibrary/IPA for a given iOS app
argument-hint: "<app name>"
allowed-tools:
  - exec
  - read
  - grep
  - glob
  - web_search
  - webfetch
---

Search the third-party IPA libraries cataloged by the [IPAlibrary/IPA](https://github.com/IPAlibrary/IPA) repo for the iOS app the user names. Report which libraries carry it, with links and versions.

## Context

The repo hosts **no IPAs itself** — its README is a list of ~22 external library sites plus a small TrollStore IPA table. So "check the repo" means checking each library it links to.

## Procedure

1. **Fetch the current library list** (it may have changed):
   ```
   curl -sL https://raw.githubusercontent.com/IPAlibrary/IPA/main/README.md
   ```
   Extract every outbound library link. Also grep the README itself for the app name in case it was added to the inline IPA table.

2. **Check each library.** Sites fall into these categories:

   - **GitHub-hosted catalogs** — download the app list and grep it:
     - `swaggyP36000/TrollStore-IPAs` → `raw.githubusercontent.com/swaggyP36000/TrollStore-IPAs/main/README.md`
     - `portatiilshop/repoipa` (Reppia) → `raw.githubusercontent.com/portatiilshop/repoipa/main/apps.json` (parse JSON, match name/bundleId case-insensitively)
   - **decrypt.day** — clean decrypted official IPAs. Search results are JS-rendered, so instead find the app's App Store ID (via `web_search` for `"<app>" site:decrypt.day`, or the App Store page / iTunes lookup `https://itunes.apple.com/search?term=<app>&entity=software&country=us`), then fetch `https://decrypt.day/app/id<ID>` directly with a browser User-Agent. A 200 with the app name in the page = available; the latest version appears in the meta tags.
   - **WordPress-style sites** (ipaomtk.com, ipalibrary.me, ipalibrary.net, tweakhome.app, iosvizor.com, iosgodsipa.com, ipa.cypwn.xyz, ipa.zeejb.com, and similar) — fetch `https://<site>/?s=<appname>` with `-A "Mozilla/5.0"`, then grep the HTML for `href="..."` containing the app slug, **excluding** `?s=` and `/feed/` matches (those are just the search box echoing the query back — not real results).
   - **Complement with web search** for anything uncertain: `"<app>" ipa site:<domain>` works well (Google indexes these sites even when their on-site search is broken or JS-only).

3. **Expect failures — don't retry forever.** From past sweeps: ipa.kekuk.com blocks bots (403), iosninja.io and ipa-staff.interleaf.ie are often unreachable, and ipa.cobdy.com / ipa.uncover-jailbreak.com / appdbpro.com / cokernutx.com return 404 on `?s=`. Senumy and OneJailbreak are listed in the README with no URL. Mark these "couldn't verify" and move on.

4. **Report** in this shape:
   - Table of libraries that have the app: site, URL, version, and whether it's clean/decrypted vs. tweaked ("Unlocked", "++", "MOD", "Pro" = tampered build that bypasses IAP).
   - Libraries checked with no result.
   - Libraries that couldn't be verified.
   - A one-line recommendation: prefer decrypt.day (unmodified binaries) over tweaked builds; note that tweaked IPAs require trusting the patcher.
   - If a major IPA source outside the repo's list also carries it (e.g. PGYER IPAHUB), mention it as a bonus.
