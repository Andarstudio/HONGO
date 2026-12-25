# HONGO Windows plan

Status: **plan only**. Nothing in this document has been compiled or tested.

## 1. Gecko baseline
- Base on Firefox ESR from the official Mozilla source (mozilla-central / ESR release branch).
- Pin the exact upstream revision in `platforms/windows/GECKO_REV`. This file does not exist yet; a revision must be chosen and recorded before any build work.
- Keep HONGO changes as an overlay/patch series under `platforms/windows/patches/`, never as untracked in-place edits to upstream.
- Preserve all Mozilla and third-party license and notice files (see README: upstream code is not relicensed).

## 2. Build environment
- Windows 10/11 x64, Visual Studio 2022 Build Tools (C++), MozillaBuild, Rust and Python as required by the pinned revision (via `mach bootstrap`).
- A full Gecko build needs tens of GB of disk and substantial RAM and time. Per `docs/ARCHITECTURE.md`, it may exceed standard hosted-runner limits, so a Gecko build workflow is **not** added until the source tree, pinned dependencies, build scripts and runner requirements exist.
- `platforms/windows/mozconfig.draft` is an untested starting point, not an active config.

## 3. Branding (`browser/branding/hongo`)
- `configure.sh`, locale strings, logo assets (ico/png/svg), app name `hongo`.
- Remove Mozilla trademarks and logos from the shipped product; keep license notices.

## 4. UI customization order
1. Black default theme with Light alternative.
2. DuckDuckGo default search with selectable alternatives and custom search URL.
3. Remove Google service dependencies and disable telemetry at build time and by policy.
4. Bookmarks/folders, manual site entries, history, download manager.
5. Private sessions, Quick Private Close, suspicious-download warnings, Theme Studio, wallpapers.

Each feature must be implemented and tested before it is described as working.

## 5. CI
- Existing `validate.yml` keeps validating repository structure.
- When `GECKO_REV` exists, extend validation to require it.
- Add a Windows build workflow only when real build steps exist and have run successfully at least once.
