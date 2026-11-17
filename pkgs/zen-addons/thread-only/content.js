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
  if (!on || !S.hideRecommendations) for (const e of document.querySelectorAll(".to-reco")) e.classList.remove("to-reco");
  if (!on) return;
  const kind = toClassify(location.href, S);
  for (const k of KINDS) root.classList.toggle("to-" + k, k === kind);
  for (const f of FEATURES) root.classList.toggle("to-off-" + f, !S[f]);
  root.style.setProperty("--to-width", S.contentWidth + "px");
  markLinks();
  hideReco();
}

// Recommendation modules Reddit renders without a stable id (mostly on phones, where the right rail
// is folded into the page): find them by their heading and hide the whole section.
const RECO_HEADING = /^(top posts|top posts of|people also (ask|ask about|search for)|related (posts|answers|communities|searches)|more posts you may like|recommended( for you)?|trending( today| now)?|popular (posts|communities|right now)|you might also like|similar (posts|communities)|more from r\/|discover more|posts you may like|keep reading)/i;
const STOP = "main, #main-content, shreddit-app, body, #subgrid-container, .main-container, aside, faceplate-partial#subreddit-right-rail__partial";
const KEEP = "shreddit-post, shreddit-comment-tree, #comment-tree, .wiki-content, shreddit-subreddit-header";
const HEADINGS = "h2, h3, h4, [role=heading], .text-headline, summary";
const headings = el => el.querySelectorAll(HEADINGS).length + (el.matches(HEADINGS) ? 1 : 0);
function hideReco() {
  if (!(S && Settings.active(S) && S.hideRecommendations)) return;
  const kind = toClassify(location.href, S);
  if (kind !== "thread" && kind !== "about" && kind !== "wiki") return;
  for (const h of document.querySelectorAll(HEADINGS)) {
    if (h.children.length > 2 || h.closest(".to-reco") || !RECO_HEADING.test((h.textContent || "").trim())) continue;
    // climb to the section's outer box, stopping before the page, the post/comments or a neighbouring section
    let sec = h;
    for (let p = sec.parentElement; p && !p.matches(STOP); p = p.parentElement) {
      if (p.querySelector(KEEP) || headings(p) > headings(sec)) break;
      sec = p;
    }
    if (sec !== h) sec.classList.add("to-reco");
  }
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
  requestAnimationFrame(() => { pending = false; markLinks(); hideReco(); });
}).observe(document, { childList: true, subtree: true });

function load(s) { S = s; apply(); Settings.watchPause(s, load); }
Settings.get().then(load);
Settings.onChange(load);
