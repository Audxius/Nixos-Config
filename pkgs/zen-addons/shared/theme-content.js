"use strict";
// Shared by both Neon Terminal themes. theme-config.js defines THEME before this file.
// Adds html.nt + html.<prefix> immediately (default neon look before settings load), then applies
// the palette as inline CSS variables and switches effects via html.nt-off-<x> classes.
const root = document.documentElement;
root.classList.add("nt", THEME.prefix);

const EFFECTS = ["scanlines", "grid", "vignette", "glow", "square", "labels"];
const VARS = ["--nt-bg", "--nt-panel", "--nt-panel-2", "--nt-text", "--nt-strong", "--nt-dim",
  "--nt-c1", "--nt-c2", "--nt-c3", "--nt-c4", "--nt-c5", "--nt-font", "--nt-scale", "--nt-scan"];
let S = null;

function apply() {
  const on = S && S.enabled;
  root.classList.toggle("nt", !!on);
  root.classList.toggle(THEME.prefix, !!on);
  if (!on) { for (const v of VARS) root.style.removeProperty(v); hole(false); return; }
  for (const decl of paletteVars(S, THEME.siteFont).split(";")) {
    const i = decl.indexOf(":");
    root.style.setProperty(decl.slice(0, i), decl.slice(i + 1));
  }
  for (const e of EFFECTS) root.classList.toggle("nt-off-" + e, S[e] === false);
  root.classList.toggle("nt-prompt", !!S.prompt);
  pageClasses();
}

let lastPath = "";
function pageClasses() {
  if (location.pathname === lastPath) return;
  lastPath = location.pathname;
  for (const [cls, test] of Object.entries(THEME.pages || {})) root.classList.toggle(cls, test(location.pathname));
}
setInterval(() => { if (S && S.enabled) pageClasses(); }, 300);

// Optional: keep the overlays (scanlines/vignette) off the video player.
let holeTimer = null, holeUpdate = null, holeListeners = false;
function hole(want) {
  if (!want) { clearInterval(holeTimer); holeTimer = null; root.classList.remove("nt-hole"); return; }
  if (holeTimer) return;
  const update = () => {
    const p = THEME.videoSelector && document.querySelector(THEME.videoSelector);
    const r = p && p.getBoundingClientRect();
    if (!r || r.width < 50 || r.height < 50 || r.bottom < 0 || r.top > innerHeight) { root.classList.remove("nt-hole"); return; }
    root.style.setProperty("--nt-hx", r.left + "px");
    root.style.setProperty("--nt-hy", r.top + "px");
    root.style.setProperty("--nt-hw", r.width + "px");
    root.style.setProperty("--nt-hh", r.height + "px");
    root.classList.add("nt-hole");
  };
  holeTimer = setInterval(update, 250);
  holeUpdate = update;
  if (!holeListeners) {
    holeListeners = true;
    addEventListener("scroll", () => holeTimer && requestAnimationFrame(holeUpdate), { passive: true });
    addEventListener("resize", () => holeTimer && holeUpdate());
  }
  update();
}

function load(s) {
  S = s; lastPath = ""; apply();
  if (THEME.videoSelector) hole(s.enabled && s.videoScanlines === false && (s.scanlines !== false || s.vignette !== false));
}
Settings.get().then(load);
Settings.onChange(load);
