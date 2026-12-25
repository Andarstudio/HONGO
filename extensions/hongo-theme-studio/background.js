async function applyTheme() {
  const state = await loadState();
  await browser.theme.update(buildTheme(resolveDef(state)));
}

browser.runtime.onStartup.addListener(applyTheme);
browser.runtime.onInstalled.addListener(applyTheme);
browser.storage.onChanged.addListener(applyTheme);
browser.browserAction.onClicked.addListener(() => browser.runtime.openOptionsPage());
applyTheme();
