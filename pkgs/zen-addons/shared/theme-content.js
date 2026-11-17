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

// Optional: keep the overlays (scanlines/vignette) off media. THEME.hole = { selector, key, min }:
// when setting `key` is false, every visible element matching `selector` (at least `min` px each way)
// gets a hole cut in both overlays. effects.css reads --nt-mask / --nt-mask-comp.
const MAX_HOLES = 24;
let holeTimer = null, holeListeners = false, lastMask = "";
function holeUpdate() {
  const { selector, min = 50 } = THEME.hole;
  const boxes = [];
  for (const el of document.querySelectorAll(selector)) {
    const r = el.getBoundingClientRect();
    if (r.width < min || r.height < min || r.bottom < 0 || r.top > innerHeight || r.right < 0 || r.left > innerWidth) continue;
    // skip media nested inside a box we already cut (gallery > img)
    if (boxes.some(b => r.left >= b.left - 1 && r.top >= b.top - 1 && r.right <= b.right + 1 && r.bottom <= b.bottom + 1)) continue;
    boxes.push(r);
    if (boxes.length >= MAX_HOLES) break;
  }
  if (!boxes.length) { if (lastMask) { root.classList.remove("nt-hole"); lastMask = ""; } return; }
  // full layer on top, holes below: holes are unioned (add), then subtracted from the full layer
  const px = v => Math.round(v) + "px";
  const mask = ["linear-gradient(#000 0 0)", ...boxes.map(r => `linear-gradient(#000 0 0) ${px(r.left)} ${px(r.top)} / ${px(r.width)} ${px(r.height)} no-repeat`)].join(", ");
  if (mask === lastMask) return;
  lastMask = mask;
  root.style.setProperty("--nt-mask", mask);
  root.style.setProperty("--nt-mask-comp", ["subtract", ...boxes.map(() => "add")].join(", "));
  root.classList.add("nt-hole");
}
function hole(want) {
  if (!want) { clearInterval(holeTimer); holeTimer = null; lastMask = ""; root.classList.remove("nt-hole"); return; }
  if (holeTimer) return;
  holeTimer = setInterval(holeUpdate, 250);
  if (!holeListeners) {
    holeListeners = true;
    addEventListener("scroll", () => holeTimer && requestAnimationFrame(holeUpdate), { passive: true, capture: true });
    addEventListener("resize", () => holeTimer && holeUpdate());
  }
  holeUpdate();
}

function load(s) {
  S = s; lastPath = ""; apply();
  root.classList.toggle("nt-media-fx", !!(THEME.hole && s[THEME.hole.key]));
  if (THEME.hole) hole(s.enabled && s[THEME.hole.key] === false && (s.scanlines !== false || s.vignette !== false));
  if (typeof themeLoaded === "function") themeLoaded(s);   // per-site extras (mobile YouTube)
}
Settings.get().then(load);
Settings.onChange(load);
