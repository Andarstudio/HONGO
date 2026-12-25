# Building HONGO (UNVERIFIED)

No build has run yet. Run the **Build** workflow manually (Actions tab) and fix what fails.

| Target | Output | Notes |
|---|---|---|
| Linux | `hongo-linux-x86_64.tar.gz` | repacked from `mach package` |
| Windows | `.zip` from `mach package` | MozillaBuild + VS 2022 on windows-2022 |
| Android | GeckoView `.aar` | library only; a full APK needs a Fenix-based app layer |

Local: `bash scripts/build-gecko.sh <linux|windows|android>`.

## Known gaps
- Gecko pinned to `140.0esr` (`platforms/gecko/GECKO_VERSION`): bump to the latest 140.x ESR for security fixes. Integrity is checked against Mozilla's published SHA256SUMS, not a pinned hash or signature.
- Branding only renames strings; icons and logos are still upstream's.
- Prefs disable telemetry/studies. DuckDuckGo as default engine, Black theme, Theme Studio, Download Manager warnings, wallpapers and bookmarks UI are **not implemented**.
- `extensions/hongo-quickclose` is source only: not bundled into builds and not yet allowed in private windows by default.
- Hosted runners may run out of disk/time for full Gecko builds.
- iOS (WebKit) not started.
