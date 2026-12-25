# HONGO architecture

## Product layers

- **Shared product specification:** navigation behavior, settings, theme model, bookmarks, history policy, download UX and privacy rules.
- **Shared design system:** layout tokens, typography, icons, colors and responsive components.
- **Platform adapters:** browser engine, storage, file picker, downloads, notifications and OS integrations.
- **Engine implementations:** customized Gecko desktop source on Windows/Linux, GeckoView on Android, and WebKit on iOS.

## Engine matrix

| Platform | Engine integration |
|---|---|
| Windows | Customized Gecko desktop browser source |
| Linux | Customized Gecko desktop browser source |
| Android | GeckoView |
| iOS | WKWebView / WebKit |

A common interface does not mean identical engine internals. Cookies, extensions, downloads, content blocking and system integrations require platform-specific implementations and tests.

## Private-session requirements

Private browsing contexts must be separated from normal contexts. Quick Private Close must close all private tabs, stop private-session tasks, and clear temporary cookies, storage, cache and session metadata where the platform API permits. It must not erase files the user explicitly saved outside the temporary session area. Cleanup limitations must be documented and tested per platform.

## Security requirements

Download warnings should be based on explainable signals such as file type mismatches, known threat intelligence where available, and reputation checks. Unknown does not mean malicious; absence of a detection does not mean safe. Avoid uploading file contents or browsing data to third-party scanners by default.

## Build strategy

GitHub Actions is the planned CI system. Start with repository validation. Add real platform compilation workflows only after the corresponding source tree, pinned dependencies, build scripts, runner requirements and artifact verification are established. Full Gecko builds are resource-intensive and may exceed standard hosted-runner disk or time limits.