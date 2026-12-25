const HONGO_THEMES = {
  black: {
    name: "Black",
    colors: {
      frame: "#000000", frame_inactive: "#000000",
      tab_background_text: "#9a9a9a", tab_selected: "#1a1a1a", tab_text: "#ffffff", tab_line: "#00e5ff",
      toolbar: "#0a0a0a", toolbar_text: "#ffffff", bookmark_text: "#ffffff", icons: "#ffffff",
      toolbar_field: "#1a1a1a", toolbar_field_text: "#ffffff", toolbar_field_border: "#333333",
      toolbar_top_separator: "#222222", toolbar_bottom_separator: "#222222",
      popup: "#111111", popup_text: "#ffffff", popup_border: "#333333",
      sidebar: "#000000", sidebar_text: "#ffffff", sidebar_border: "#222222",
      ntp_background: "#000000", ntp_text: "#ffffff"
    }
  },
  light: {
    name: "Light",
    colors: {
      frame: "#e9e9ee", frame_inactive: "#f2f2f5",
      tab_background_text: "#444444", tab_selected: "#ffffff", tab_text: "#111111", tab_line: "#0060df",
      toolbar: "#ffffff", toolbar_text: "#111111", bookmark_text: "#111111", icons: "#333333",
      toolbar_field: "#f0f0f4", toolbar_field_text: "#111111", toolbar_field_border: "#cccccc",
      toolbar_top_separator: "#dddddd", toolbar_bottom_separator: "#dddddd",
      popup: "#ffffff", popup_text: "#111111", popup_border: "#cccccc",
      sidebar: "#ffffff", sidebar_text: "#111111", sidebar_border: "#dddddd",
      ntp_background: "#ffffff", ntp_text: "#111111"
    }
  }
};

function customColors(p) {
  return {
    frame: p.frame, frame_inactive: p.frame,
    toolbar: p.toolbar, toolbar_text: p.text, bookmark_text: p.text, icons: p.text,
    tab_text: p.text, tab_background_text: p.text, tab_selected: p.toolbar, tab_line: p.accent,
    toolbar_field: p.field, toolbar_field_text: p.text, toolbar_field_border: p.accent,
    popup: p.toolbar, popup_text: p.text, popup_border: p.accent,
    sidebar: p.toolbar, sidebar_text: p.text, sidebar_border: p.accent,
    ntp_background: p.frame, ntp_text: p.text
  };
}

async function loadState() {
  return browser.storage.local.get({ active: "black", custom: [], wallpaper: null });
}

function resolveDef(state) {
  let def = HONGO_THEMES.black;
  if (HONGO_THEMES[state.active]) {
    def = HONGO_THEMES[state.active];
  } else if (state.active.startsWith("custom:")) {
    const c = state.custom.find((x) => "custom:" + x.name === state.active);
    if (c) def = c;
  }
  return Object.assign({}, def, { wallpaper: state.wallpaper });
}

function buildTheme(def) {
  const t = { colors: Object.assign({}, def.colors) };
  if (def.wallpaper) t.images = { theme_frame: def.wallpaper };
  return t;
}
