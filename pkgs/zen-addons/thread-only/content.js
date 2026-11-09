"use strict";
// Reddit navigates client-side, which webRequest can't see. This script:
//  - tags <html> with the page kind and the switched-off features (focus.css keys off these),
//  - swallows clicks on links to blocked pages,
//  - reloads when the URL changes to a blocked page (the background script then blocks it).
// `to` is added immediately so the default look applies before settings have loaded.
const root = document.documentElement;
root.classList.add("to");

let S = null;
const KINDS = ["thread", "about", "wiki", "subfeed", "other"];
const FEATURES = ["hideHeader", "hideLeftNav", "hideRightRail", "hideRecommendations", "hideAds",
  "hideJoin", "hideCommentSearch", "hideOneTap", "centerLayout", "deadLinks"];

function apply() {
  const on = S && Settings.active(S);
  root.classList.toggle("to", !!on);
  if (!on) return;
  const kind = toClassify(location.href, S);
  for (const k of KINDS) root.classList.toggle("to-" + k, k === kind);
  for (const f of FEATURES) root.classList.toggle("to-off-" + f, !S[f]);
  root.style.setProperty("--to-width", S.contentWidth + "px");
  markLinks();
}

function markLinks() {
  const dead = S && Settings.active(S) && S.deadLinks;
  for (const a of document.querySelectorAll("a[href]")) {
    const block = dead && toClassify(a.href, S) === "block";
    if (block !== a.classList.contains("to-dead")) a.classList.toggle("to-dead", block);
  }
}

addEventListener("click", e => {
  if (!S || !Settings.active(S)) return;
  const a = e.composedPath().find(n => n.tagName === "A" && n.href);
  if (a && toClassify(a.href, S) === "block") { e.preventDefault(); e.stopImmediatePropagation(); }
}, true);

let last = location.href;
function check() {
  if (location.href === last) return;
  last = location.href;
  if (S && Settings.active(S)) {
    const k = toClassify(last, S);
    if (k === "block" || k === "toAbout") return location.reload();
  }
  apply();
}
setInterval(check, 300);
addEventListener("popstate", check);

let pending = false;
new MutationObserver(() => {
  if (pending) return;
  pending = true;
  requestAnimationFrame(() => { pending = false; markLinks(); });
}).observe(document, { childList: true, subtree: true });

function load(s) { S = s; apply(); Settings.watchPause(s, load); }
Settings.get().then(load);
Settings.onChange(load);
