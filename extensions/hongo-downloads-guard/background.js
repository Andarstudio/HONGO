// Heuristic warnings only. A download without a warning is NOT guaranteed safe.
const RISKY = new Set(["exe", "msi", "scr", "bat", "cmd", "com", "ps1", "vbs", "vbe", "js", "jse",
                       "jar", "apk", "dmg", "pkg", "lnk", "hta", "reg", "sh", "appimage"]);
const DOC = new Set(["pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt", "jpg", "jpeg",
                     "png", "gif", "mp4", "mp3", "zip"]);
const pending = new Map();
const seen = new Set();

function fileName(item) {
  let n = (item.filename || "").split(/[\\/]/).pop();
  if (!n) {
    try { n = decodeURIComponent(new URL(item.url).pathname.split("/").pop() || ""); } catch (e) { n = ""; }
  }
  return n;
}

function analyze(item) {
  const name = fileName(item);
  const parts = name.toLowerCase().split(".").slice(1);
  const last = parts[parts.length - 1] || "";
  const mime = (item.mime || "").toLowerCase();
  const out = [];
  if (RISKY.has(last)) out.push("\"" + name + "\" is an executable or script type (." + last + ") that can run code on your device.");
  if (parts.length >= 2 && DOC.has(parts[parts.length - 2]) && RISKY.has(last)) {
    out.push("Double extension: it looks like a ." + parts[parts.length - 2] + " file but is really ." + last + ".");
  }
  if (DOC.has(last) && /x-msdownload|x-dosexec|x-sh|x-msi|java-archive|vnd\.android/.test(mime)) {
    out.push("Type mismatch: named ." + last + " but served as " + mime + ".");
  }
  if (/^http:/i.test(item.url) && out.length) out.push("Downloaded over an insecure (http) connection.");
  return out;
}

async function inspect(item) {
  if (seen.has(item.id)) return;
  const name = fileName(item);
  if (!name) return;
  seen.add(item.id);
  const signals = analyze(item);
  if (!signals.length) return;
  pending.set(item.id, { name, signals });
  try { await browser.downloads.pause(item.id); } catch (e) { /* may already be complete */ }
  browser.tabs.create({ url: browser.runtime.getURL("warning.html") + "?id=" + item.id });
}

browser.downloads.onCreated.addListener((item) => inspect(item));
browser.downloads.onChanged.addListener(async (delta) => {
  if (!delta.filename && !delta.mime) return;
  const r = await browser.downloads.search({ id: delta.id });
  if (r[0]) inspect(r[0]);
});

browser.runtime.onMessage.addListener(async (msg) => {
  if (msg.type === "get") return pending.get(msg.id) || null;
  if (msg.type === "keep") {
    try { await browser.downloads.resume(msg.id); } catch (e) { /* ignore */ }
    pending.delete(msg.id);
    return true;
  }
  if (msg.type === "delete") {
    try { await browser.downloads.cancel(msg.id); } catch (e) { /* ignore */ }
    try { await browser.downloads.removeFile(msg.id); } catch (e) { /* ignore */ }
    try { await browser.downloads.erase({ id: msg.id }); } catch (e) { /* ignore */ }
    pending.delete(msg.id);
    return true;
  }
});
