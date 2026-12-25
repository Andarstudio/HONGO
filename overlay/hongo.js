// Appended to browser/app/profile/firefox.js by scripts/apply-overlay.sh (UNVERIFIED)
pref("datareporting.healthreport.uploadEnabled", false);
pref("datareporting.policy.dataSubmissionEnabled", false);
pref("toolkit.telemetry.enabled", false);
pref("toolkit.telemetry.unified", false);
pref("toolkit.telemetry.archive.enabled", false);
pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
pref("browser.newtabpage.activity-stream.telemetry", false);
pref("app.shield.optoutstudies.enabled", false);
pref("browser.safebrowsing.downloads.remote.enabled", false);
pref("browser.contentblocking.category", "strict");
// Bundled HONGO extensions are unsigned; this only works on unbranded/ESR builds like ours.
pref("xpinstall.signatures.required", false);
pref("extensions.installDistroAddons", true);
pref("extensions.autoDisableScopes", 0);
