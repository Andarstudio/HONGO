# Building HONGO (UNVERIFIED)

No full build has run yet. The **Static checks** workflow runs on every push; the **Build** and **Build iOS** workflows are manual (Actions tab) until a run succeeds.

| Target | Output | Workflow |
|---|---|---|
| Linux | `hongo-linux-x86_64.tar.gz` | Build |
| Windows | `hongo-windows-x86_64.zip` | Build |
| Android | GeckoView `.aar` (library, not an APK) | Build |
| iOS | simulator `.app` (unsigned) | Build iOS |

Local desktop/Android: `bash scripts/build-gecko.sh <linux|windows|android>`.

## What is implemented (all untested in a real build)
- **DuckDuckGo default**: `distribution/policies.json` (`SearchEngines.Default`), injected into the package by `scripts/hongo_pack.py`. Users can still pick another engine.
- **Telemetry and studies off**: policy plus `overlay/hongo.js` prefs.
- **Black theme (default) and Light + Theme Studio**: `extensions/hongo-theme-studio` (custom colors, gradient and image wallpapers for the browser frame).
- **Bookmarks UI**: `extensions/hongo-bookmarks` sidebar (Alt+Shift+B): folders, search, manual add by name and domain.
- **Download warnings**: `extensions/hongo-downloads-guard` pauses downloads that look suspicious (risky type, double extension, type mismatch, insecure http) and asks keep or delete. Heuristics only, not a virus scan.
- **Quick Close**: `extensions/hongo-quickclose` closes all private windows. Not yet set to run in private windows by default.
- **Big H icon**: `scripts/make-icons.py` (Pillow) generates the icons applied to desktop branding and the iOS app; `branding/logo.svg` is the vector.
- **iOS**: SwiftUI + WKWebView app in `ios/` (XcodeGen): tabs, private tabs (non-persistent data store), Quick Close, bookmarks with folders and manual add, history, DuckDuckGo default with alternatives, Black/Light theme.

## Known gaps
- Extensions are bundled as unsigned XPIs in `distribution/extensions/`. Whether Gecko auto-installs them this way is unverified; the fallback is a build-time patch.
- Gecko is pinned to `140.0esr` (`platforms/gecko/GECKO_VERSION`); bump to the latest 140.x ESR. Integrity is checked against Mozilla's published SHA256SUMS only.
- Branding file mapping for icons follows upstream's `unofficial` layout and may need fixes. Android has no branding or icons yet.
- Android output is the GeckoView library only; a full APK needs a Fenix-based app layer.
- iOS: no Download Manager, no Theme Studio or wallpapers, no suspicious-download warnings; no App Store signing.
- Wallpapers on desktop apply to the browser frame only, not a new-tab page.
- Hosted runners may run out of disk or time for full Gecko builds.
