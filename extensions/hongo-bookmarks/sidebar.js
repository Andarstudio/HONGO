const $ = (id) => document.getElementById(id);
const ROOT_NAMES = {
  "toolbar_____": "Bookmarks Toolbar",
  "menu________": "Bookmarks Menu",
  "unfiled_____": "Other Bookmarks",
  "mobile______": "Mobile Bookmarks"
};

function el(tag, cls, text) {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  if (text !== undefined) e.textContent = text;
  return e;
}

function bookmarkRow(node) {
  const row = el("div", "bm");
  const left = el("div");
  left.append(el("span", "", node.title || node.url), el("small", "", node.url));
  left.onclick = () => browser.tabs.update({ url: node.url });
  const del = el("button", "x", "x");
  del.title = "Delete";
  del.onclick = (e) => { e.stopPropagation(); browser.bookmarks.remove(node.id); };
  row.append(left, del);
  return row;
}

function collect(node, depth, folders, items) {
  if (node.id === "root________") {
    (node.children || []).forEach((c) => collect(c, 0, folders, items));
    return;
  }
  if (node.url) { items.push({ node, depth }); return; }
  folders.push({ id: node.id, label: "\u00A0\u00A0".repeat(depth) + (ROOT_NAMES[node.id] || node.title) });
  items.push({ node, depth, folder: true });
  (node.children || []).forEach((c) => collect(c, depth + 1, folders, items));
}

async function render() {
  const [root] = await browser.bookmarks.getTree();
  const folders = [], items = [];
  collect(root, 0, folders, items);

  const sel = $("folder");
  const prev = sel.value;
  sel.textContent = "";
  folders.forEach((f) => { const o = el("option", "", f.label); o.value = f.id; sel.append(o); });
  if (prev) sel.value = prev;

  const q = $("q").value.trim().toLowerCase();
  const tree = $("tree");
  tree.textContent = "";
  items.forEach(({ node, depth, folder }) => {
    if (q) {
      if (folder) return;
      if (!((node.title || "").toLowerCase().includes(q) || node.url.toLowerCase().includes(q))) return;
      tree.append(bookmarkRow(node));
      return;
    }
    if (folder) {
      const h = el("div", "folder", ROOT_NAMES[node.id] || node.title);
      h.style.marginLeft = depth * 12 + "px";
      if (!ROOT_NAMES[node.id]) {
        const del = el("button", "x", "x");
        del.title = "Delete folder";
        del.onclick = () => { if (confirm("Delete this folder and everything in it?")) browser.bookmarks.removeTree(node.id); };
        h.append(" ", del);
      }
      tree.append(h);
    } else {
      const r = bookmarkRow(node);
      r.style.marginLeft = depth * 12 + "px";
      tree.append(r);
    }
  });
}

function normalizeDomain(d) {
  d = d.trim();
  if (!d || /\s/.test(d)) return null;
  const full = /^[a-z][a-z0-9+.-]*:\/\//i.test(d) ? d : "https://" + d;
  try { return new URL(full); } catch (e) { return null; }
}

$("add").onclick = async () => {
  const u = normalizeDomain($("domain").value);
  if (!u) { $("msg").textContent = "Enter a valid domain."; return; }
  await browser.bookmarks.create({
    parentId: $("folder").value || "unfiled_____",
    title: $("name").value.trim() || u.hostname,
    url: u.href
  });
  $("name").value = ""; $("domain").value = ""; $("msg").textContent = "Added.";
};

$("addFolder").onclick = async () => {
  const n = $("folderName").value.trim();
  if (!n) return;
  await browser.bookmarks.create({ parentId: $("folder").value || "unfiled_____", title: n });
  $("folderName").value = "";
};

$("q").oninput = render;
["onCreated", "onRemoved", "onChanged", "onMoved"].forEach((ev) => browser.bookmarks[ev].addListener(render));
render();
