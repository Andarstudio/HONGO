// Closing a private window makes Firefox discard its cookies, cache and storage.
// Files the user explicitly saved to disk are NOT touched.
// Must be allowed in private windows (not yet configured by default).
browser.browserAction.onClicked.addListener(async () => {
  const wins = await browser.windows.getAll({ windowTypes: ["normal"] });
  await Promise.all(wins.filter((w) => w.incognito).map((w) => browser.windows.remove(w.id)));
});
