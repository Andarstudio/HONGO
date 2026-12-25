const $ = (id) => document.getElementById(id);
let state;

function status(msg) { $("status").textContent = msg; }

async function patch(p) {
  Object.assign(state, p);
  await browser.storage.local.set(p);
  render();
}

function pickedColors() {
  return { frame: $("cFrame").value, toolbar: $("cToolbar").value, text: $("cText").value,
           accent: $("cAccent").value, field: $("cField").value };
}

function gradientDataURL(stops) {
  const c = document.createElement("canvas");
  c.width = 3000; c.height = 240;
  const ctx = c.getContext("2d");
  const g = ctx.createLinearGradient(0, 0, c.width, 0);
  stops.forEach((s, i) => g.addColorStop(i / (stops.length - 1), s));
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, c.width, c.height);
  return c.toDataURL("image/png");
}

const WALLPAPERS = {
  Midnight: ["#000000", "#0d1b2a"],
  Aurora: ["#000000", "#0b3d2e", "#1b1464"],
  Ember: ["#000000", "#3a0d0d", "#7a2e00"]
};

function render() {
  $("presetBlack").classList.toggle("on", state.active === "black");
  $("presetLight").classList.toggle("on", state.active === "light");
  const list = $("customList");
  list.textContent = "";
  state.custom.forEach((c) => {
    const row = document.createElement("div");
    const use = document.createElement("button");
    use.textContent = c.name + (state.active === "custom:" + c.name ? " (active)" : "");
    use.onclick = () => patch({ active: "custom:" + c.name });
    const del = document.createElement("button");
    del.textContent = "Delete";
    del.onclick = () => {
      const custom = state.custom.filter((x) => x.name !== c.name);
      patch({ custom, active: state.active === "custom:" + c.name ? "black" : state.active });
    };
    row.append(use, del);
    list.append(row);
  });
  $("wpState").textContent = state.wallpaper ? "Wallpaper is set." : "No wallpaper.";
}

function init() {
  $("presetBlack").onclick = () => patch({ active: "black" });
  $("presetLight").onclick = () => patch({ active: "light" });
  $("saveCustom").onclick = () => {
    const name = $("cName").value.trim();
    if (!name) { status("Enter a theme name first."); return; }
    const custom = state.custom.filter((c) => c.name !== name)
      .concat([{ name, colors: customColors(pickedColors()) }]);
    patch({ custom, active: "custom:" + name });
    status("Saved.");
  };
  const wp = $("wpPresets");
  Object.keys(WALLPAPERS).forEach((n) => {
    const b = document.createElement("button");
    b.textContent = n;
    b.onclick = () => patch({ wallpaper: gradientDataURL(WALLPAPERS[n]) });
    wp.append(b);
  });
  $("wpClear").onclick = () => patch({ wallpaper: null });
  $("wpFile").onchange = (e) => {
    const f = e.target.files[0];
    if (!f) return;
    if (f.size > 8 * 1024 * 1024) { status("Image too large (max 8 MB)."); return; }
    const r = new FileReader();
    r.onload = () => patch({ wallpaper: r.result });
    r.readAsDataURL(f);
  };
}

loadState().then((s) => { state = s; init(); render(); });
