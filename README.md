# HONGO

**Browse Beyond.**

HONGO is an open-source browser project focused on user control, privacy, and a consistent experience across desktop and mobile.

## Platform and engine plan

| Platform | Engine | Development order |
|---|---|---:|
| Windows | Customized Mozilla Gecko desktop browser | 1 |
| Linux | Customized Mozilla Gecko desktop browser | 2 |
| Android | GeckoView | 3 |
| iOS | WebKit (WKWebView) | 4 |

The goal is one HONGO interface and shared product behavior, with platform-specific engine adapters. Rendering and some capabilities will necessarily differ by engine and operating system.

## Product principles

- Black theme by default, with Light mode and a Theme Studio for creating and editing themes.
- Wallpaper backgrounds from user-selected device files, supported system wallpaper integrations, built-in choices, solid colors and gradients.
- DuckDuckGo as the default search provider; users can select another provider or configure a custom search URL.
- Local-first bookmarks, folders, manual website entries, browsing history and download records.
- Private sessions isolated from normal browsing data, with a Quick Private Close action that closes all private tabs and clears temporary session data.
- Download manager with progress controls and clear warnings for suspicious downloads. A clean scan is not a guarantee that a file is safe.
- No Google services requirement, no browsing-profile analytics, and no unnecessary telemetry.

## Privacy boundaries

Private browsing does not make a user invisible to websites, network operators, employers/schools, or internet providers. Files deliberately saved to device storage remain there after a private session closes. HONGO must never silently delete user files. Private downloads should be isolated and temporary only until the user explicitly saves or exports them.

## Open-source license

HONGO project code is licensed under the Mozilla Public License 2.0 (MPL-2.0). See [LICENSE](LICENSE). Third-party components retain their own licenses and notices; Gecko, GeckoView, WebKit and bundled dependencies must be audited individually. Do not imply that all upstream code is relicensed under MPL-2.0.

## Development status

This repository currently contains project documentation and CI scaffolding. It is **not yet a working browser**, and no installable builds are available yet. The first engineering milestone is a reproducible Windows Gecko development baseline, followed by HONGO branding and UI customization. GitHub Actions will initially validate repository structure; platform build workflows will be added only when their actual build environments and scripts exist.

## Planned development order

1. Windows — customize the desktop Gecko browser source and build a baseline.
2. Linux — port and validate the customized desktop browser.
3. Android — implement HONGO using GeckoView.
4. iOS — implement the same HONGO experience using WebKit, subject to Apple's current distribution rules.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Security issues should be reported privately to the maintainers rather than posted publicly as exploitable details.