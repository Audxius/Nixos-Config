"use strict";
// YouTube is a single-page app: most navigation never hits the network as a page load.
// This script tags <html> (focus.css keys off it), rewrites/swallows links, catches URL
// changes, builds the two-link top nav and blocks hover previews.
// Never toggle html[dark] from here: changing YouTube's theme mid-load resets the player (no autoplay).
const root = document.documentElement;
root.classList.add("so");
// m.youtube.com is a different app (ytm-* elements, bottom tab bar instead of a sidebar).
const MOBILE = location.hostname.startsWith("m.");
root.classList.toggle("so-m", MOBILE);

let S = null;
const FEATURES = ["hideShorts", "subsChronological", "hideSuggestions", "fullWidthWatch", "hideEndscreen",
  "hideComments", "hideLiveChat", "topNav", "hideLogo", "hideAccountChrome", "hideMemberships", "hideVoiceAI", "noHoverPreview"];
const on = () => S && Settings.active(S);

function pageKind() {
  const p = location.pathname;
  if (p.startsWith("/feed/subscriptions")) return "subs";
  if (p.startsWith("/watch")) return "watch";
  if (p.startsWith("/results")) return "search";
  if (p.startsWith("/feed/you") || p.startsWith("/feed/history") || p.startsWith("/playlist")) return "you";
  return "other";
}

function apply() {
  root.classList.toggle("so", !!on());
  if (!on()) { document.querySelector(".so-nav")?.remove(); return; }
  root.dataset.soPage = pageKind();
  for (const f of FEATURES) root.classList.toggle("so-off-" + f, !S[f]);
  root.classList.toggle("so-home", S.homeRedirect !== "off");
  root.style.setProperty("--so-cols", S.gridColumns);
  sweep();
}

let last = "";
function check() {
  if (location.href === last) return;
  last = location.href;
  if (on()) {
    const k = soClassify(location.href, S);
    if (k === "home") return location.replace(soLanding(S, location.href));
    if (k === "block") return location.replace(browser.runtime.getURL("blocked.html") + "?from=" + encodeURIComponent(location.href));
  }
  if (S) apply();
}
setInterval(check, 250);
addEventListener("popstate", check);
addEventListener("yt-navigate-finish", check);

// Mobile home/Shorts buttons aren't links: the logo is a <button> and the bottom tabs are <div>s.
const HOME_BUTTONS = 'ytm-home-logo, ytm-pivot-bar-item-renderer:has(> [class*="w2w"])';
const SHORTS_BUTTONS = 'ytm-pivot-bar-item-renderer:has(> [class*="shorts"])';

function swallow(e) { e.preventDefault(); e.stopImmediatePropagation(); }
addEventListener("click", e => {
  if (!on()) return;
  const path = e.composedPath();
  const el = path.find(n => n.matches && n.matches(HOME_BUTTONS + ", " + SHORTS_BUTTONS));
  if (el) {
    if (el.matches(HOME_BUTTONS) && S.homeRedirect !== "off") { swallow(e); location.assign(soLanding(S, location.href)); return; }
    if (el.matches(SHORTS_BUTTONS) && S.blockShorts) { swallow(e); return; }
  }
  const a = path.find(n => n.tagName === "A" && n.getAttribute && n.getAttribute("href"));
  if (!a) return;
  const k = soClassify(a.href, S);
  if (k === "home") { swallow(e); location.assign(soLanding(S, location.href)); }
  else if (k === "block") swallow(e);
}, true);

// [ subscriptions ] [ you ]
function nav() {
  const start = document.querySelector("ytd-masthead #start");
  const existing = document.querySelector(".so-nav");
  if (!S.topNav || MOBILE) { existing?.remove(); return; }  // mobile keeps its bottom tab bar
  if (!start || existing) return;
  const n = document.createElement("nav");
  n.className = "so-nav";
  for (const [label, short, href] of [["subscriptions", "subs", "/feed/subscriptions"], ["you", "you", "/feed/you"]]) {
    const a = document.createElement("a");
    a.href = href; a.className = "so-nav-link";
    const full = document.createElement("span"); full.className = "so-full"; full.textContent = label;
    const sh = document.createElement("span"); sh.className = "so-short"; sh.textContent = short;
    a.append(full, sh);
    n.append(a);
  }
  start.append(n);
}

function sweep() {
  if (!on()) return;
  nav();
  for (const a of document.querySelectorAll(".so-nav-link")) a.classList.toggle("active", location.pathname.startsWith(a.getAttribute("href")));
  const land = new URL(soLanding(S, location.href)), landing = land.pathname + land.search;
  if (S.homeRedirect !== "off") for (const a of document.querySelectorAll("ytd-topbar-logo-renderer a, a#logo")) if (a.getAttribute("href") !== landing) a.setAttribute("href", landing);
  // "Shorts" chips / tabs
  for (const c of document.querySelectorAll("yt-chip-cloud-chip-renderer, ytm-chip-cloud-chip-renderer, chip-view-model, yt-tab-shape, tp-yt-paper-tab")) {
    const isShorts = /^\s*shorts\s*$/i.test(c.textContent);
    if (isShorts) c.classList.toggle("so-hidden", !!S.hideShorts);
  }
  // Mobile shelves titled "Shorts" whose items aren't plain /shorts/ links
  if (MOBILE) for (const h of document.querySelectorAll("ytm-shelf-renderer .shelf-header, yt-section-header-view-model, ytm-rich-section-renderer h2")) {
    if (!/^\s*shorts\s*$/i.test(h.textContent)) continue;
    const shelf = h.closest("ytm-shelf-renderer, grid-shelf-view-model, ytm-rich-section-renderer, ytm-reel-shelf-renderer");
    if (shelf) shelf.classList.toggle("so-hidden", !!S.hideShorts);
  }
}

let pending = false;
new MutationObserver(() => {
  if (pending) return;
  pending = true;
  requestAnimationFrame(() => { pending = false; sweep(); });
}).observe(document, { childList: true, subtree: true });

// No hover previews: YouTube starts inline playback on mouseenter/pointerenter over a thumbnail.
// Swallow those events (capture phase) before YouTube's handlers see them. CSS :hover still works.
const THUMB = "ytd-thumbnail, ytd-rich-item-renderer, ytd-video-renderer, ytd-grid-video-renderer, yt-lockup-view-model, #thumbnail, ytd-playlist-video-renderer";
for (const ev of ["mouseenter", "mouseover", "pointerenter", "pointerover", "mousemove"]) {
  addEventListener(ev, e => {
    if (!on() || !S.noHoverPreview) return;
    const t = e.target;
    if (t && t.closest && t.closest(THUMB) && !t.closest("#movie_player")) e.stopImmediatePropagation();
  }, true);
}

function load(s) { S = s; last = ""; check(); apply(); Settings.watchPause(s, load); }
Settings.get().then(load);
Settings.onChange(load);
