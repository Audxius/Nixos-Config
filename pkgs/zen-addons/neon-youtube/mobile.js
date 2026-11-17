"use strict";
// m.youtube.com (phones). The mobile site doesn't use the --yt-spec-* tokens theme.css re-points:
// its colours come from ~165 hashed custom properties on :root (--t + 16 hex digits) whose names
// change between YouTube builds, with a light and a dark set. So instead of a fixed list, we read
// every token's value from YouTube's own stylesheets and re-point it by what the value *is* (page
// background, panel, text, secondary text, accent of some hue), then set the result inline on <html>.
// Works from either set: in light mode lightness is mirrored first.
const NTY_MOBILE = location.hostname.startsWith("m.");
const TOKEN = /^--t[0-9a-f]{16}$/;
let ntyApplied = [];

if (NTY_MOBILE) root.classList.add("nty-m");

function parseColor(v) {
  v = v.trim().toLowerCase();
  let m = v.match(/^#([0-9a-f]{3,8})$/);
  if (m) {
    let h = m[1];
    if (h.length <= 4) h = [...h].map(c => c + c).join("");
    if (h.length !== 6 && h.length !== 8) return null;
    const n = i => parseInt(h.slice(i, i + 2), 16);
    return { r: n(0), g: n(2), b: n(4), a: h.length === 8 ? n(6) / 255 : 1 };
  }
  m = v.match(/^rgba?\(\s*([\d.]+)[\s,]+([\d.]+)[\s,]+([\d.]+)(?:[\s,/]+([\d.]+%?))?\s*\)$/);
  if (m) {
    let a = m[4] === undefined ? 1 : parseFloat(m[4]);
    if (m[4] && m[4].endsWith("%")) a /= 100;
    return { r: +m[1], g: +m[2], b: +m[3], a };
  }
  if (v === "white") return { r: 255, g: 255, b: 255, a: 1 };
  if (v === "black") return { r: 0, g: 0, b: 0, a: 1 };
  return null;
}

function hsl({ r, g, b }) {
  r /= 255; g /= 255; b /= 255;
  const max = Math.max(r, g, b), min = Math.min(r, g, b), l = (max + min) / 2, d = max - min;
  if (!d) return { h: 0, s: 0, l };
  const s = d / (1 - Math.abs(2 * l - 1));
  let h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
  h = (h * 60 + 360) % 360;
  return { h, s, l };
}

const accentFor = h => h < 20 || h >= 330 ? "--nt-c2" : h < 70 ? "--nt-c3" : h < 170 ? "--nt-c4" : h < 250 ? "--nt-c1" : "--nt-c5";

// dark = YouTube's dark set is active (light text on dark). In light mode lightness is inverted.
function mapToken(c, dark) {
  const { h, s, l: raw } = hsl(c);
  const l = dark ? raw : 1 - raw;
  if (c.a < 1) {
    if (s >= 0.2) return null;
    // translucent "ink" (white on dark / black on light) = hovers, chips, dividers -> tinted with the accent
    const ink = dark ? raw > 0.7 : raw < 0.3;
    if (ink && c.a <= 0.3) return `color-mix(in srgb, var(--nt-c1) ${Math.round(c.a * 90)}%, transparent)`;
    // translucent "surface" (frosted tab bar / top bar, sheets) -> translucent background
    if (!ink && l < 0.3 && c.a >= 0.5) return `color-mix(in srgb, var(--nt-bg) ${Math.round(c.a * 100)}%, transparent)`;
    return null;  // overlay text on video stays as it is
  }
  if (s < 0.2) {
    if (l < 0.075) return "var(--nt-bg)";
    if (l < 0.125) return "var(--nt-panel)";
    if (l < 0.3) return "var(--nt-panel-2)";
    if (l < 0.72) return "var(--nt-dim)";
    if (l < 0.88) return "var(--nt-text)";
    return "var(--nt-strong)";
  }
  const acc = accentFor(h);
  if (l < 0.35) return `color-mix(in srgb, var(${acc}) 18%, var(--nt-bg))`;   // tinted background (badges)
  return `var(${acc})`;
}

// Read YouTube's token values from its stylesheets (not getComputedStyle: our inline values would win).
let sheetSig = "";
let tokenCache = null;
function readTokens() {
  const sig = [...document.styleSheets].map(s => (s.href || "inline") + ":" + (s.ownerNode?.textContent?.length || 0)).join("|");
  if (sig === sheetSig && tokenCache) return tokenCache;
  sheetSig = sig;
  const values = new Map();
  const walk = rules => {
    for (const r of rules) {
      if (r.cssRules && r.cssRules.length) walk(r.cssRules);
      if (!r.style) continue;
      const sel = r.selectorText || "";
      if (/^(:root|html)(:root)*$/.test(sel.trim())) {
        for (let i = 0; i < r.style.length; i++) {
          const p = r.style[i];
          if (TOKEN.test(p)) { const v = r.style.getPropertyValue(p).trim(); if (v && v !== "initial") values.set(p, v); }
        }
      }
    }
  };
  for (const ss of document.styleSheets) { let rules; try { rules = ss.cssRules; } catch { continue; } walk(rules); }
  // resolve tokens that point at other tokens
  const resolve = (v, depth = 0) => {
    const m = v.match(/^var\((--t[0-9a-f]{16})(?:\s*,\s*(.+))?\)$/);
    if (!m || depth > 5) return v;
    return values.has(m[1]) ? resolve(values.get(m[1]), depth + 1) : (m[2] ? resolve(m[2], depth + 1) : v);
  };
  for (const [k, v] of values) values.set(k, resolve(v));
  tokenCache = { values };
  return tokenCache;
}

// Light or dark? Look at what YouTube itself renders: drop our overrides for a moment, read the text
// colour of a few elements, put them back. Same task, so nothing repaints in between.
function isDark() {
  const saved = ntyApplied.map(k => [k, root.style.getPropertyValue(k)]);
  for (const [k] of saved) root.style.removeProperty(k);
  let light = 0, dark = 0;
  const probes = [document.body, document.querySelector("ytm-app"),
    ...document.querySelectorAll(".media-item-details .ytAttributedStringHost, .YtmCompactMediaItemMetadata .ytAttributedStringHost, ytm-pivot-bar-renderer, .slim-video-information-title, h2")].slice(0, 12);
  for (const el of probes) {
    const c = el && parseColor(getComputedStyle(el).color);
    if (!c || c.a < 0.5) continue;
    hsl(c).l > 0.5 ? light++ : dark++;
  }
  for (const [k, v] of saved) root.style.setProperty(k, v, "important");
  return light >= dark;   // light text = dark theme
}

let lastSig = "";
function recolor() {
  if (!NTY_MOBILE) return;
  const on = S && S.enabled;
  if (!on) {
    for (const k of ntyApplied) root.style.removeProperty(k);
    ntyApplied = []; lastSig = "";
    return;
  }
  const tokens = readTokens();
  if (!tokens.values.size || sheetSig === lastSig) return;
  // only re-check the mode when YouTube's stylesheets change (that is how it switches theme)
  const dark = isDark();
  lastSig = sheetSig;
  for (const k of ntyApplied) root.style.removeProperty(k);
  ntyApplied = [];
  for (const [k, v] of tokens.values) {
    const c = parseColor(v);
    const out = c && mapToken(c, dark);
    if (out) { root.style.setProperty(k, out, "important"); ntyApplied.push(k); }
  }
  root.classList.toggle("nty-m-light", !dark);
}

if (NTY_MOBILE) {
  // stylesheets keep arriving while the app boots; after that this is a cheap signature check
  setInterval(recolor, 1000);
  addEventListener("DOMContentLoaded", recolor);
  addEventListener("load", recolor);
}

function themeLoaded() {
  if (!NTY_MOBILE) return;
  lastSig = "";
  recolor();
}
