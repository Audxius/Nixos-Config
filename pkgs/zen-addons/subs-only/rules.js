"use strict";
// "home"   -> redirect to the landing page from settings
// "block"  -> Shorts / Explore (per settings)
// "ok"     -> everything else
const SO_LANDING = {
  subscriptions: "/feed/subscriptions",
  you: "/feed/you",
  history: "/feed/history",
  watchlater: "/playlist?list=WL",
};

function soClassify(href, s) {
  let u;
  try { u = new URL(href, "https://www.youtube.com/"); } catch { return "ok"; }
  if (!/(^|\.)youtube\.com$/.test(u.hostname)) return "ok";
  const p = u.pathname;
  if (p === "/" || p === "" || /^\/index(\.html)?$/.test(p)) return s.homeRedirect !== "off" ? "home" : "ok";
  if (/^\/feed\/(explore|trending|what_to_watch)\/?$/.test(p) || /^\/gaming\/?$/.test(p)) return s.blockExplore ? "block" : "ok";
  if (/^\/(shorts|feed\/shorts|hashtag\/shorts)(\/|$)/i.test(p)) return s.blockShorts ? "block" : "ok";
  return "ok";
}

// Stay on the site the user is on (www or m.youtube.com) so mobile doesn't bounce through a second redirect.
function soLanding(s, from) {
  let origin = "https://www.youtube.com";
  try { const u = new URL(from); if (/(^|\.)youtube\.com$/.test(u.hostname)) origin = u.origin; } catch {}
  return origin + (SO_LANDING[s.homeRedirect] || SO_LANDING.subscriptions);
}
