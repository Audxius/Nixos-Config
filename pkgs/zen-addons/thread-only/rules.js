"use strict";
// What kind of Reddit page a URL is, given the current settings.
//   thread   post + comments                 -> allowed, cleaned up
//   about    subreddit About page            -> allowed
//   wiki     subreddit wiki                  -> allowed (setting)
//   subfeed  subreddit feed that is allowed  -> allowed
//   toAbout  subreddit feed                  -> redirected to its About page
//   other    login, settings, media, api...  -> untouched
//   block    everything else                 -> blocked
function toClassify(href, s) {
  let u;
  try { u = new URL(href); } catch { return "other"; }
  if (!/(^|\.)reddit\.com$/.test(u.hostname) || u.hostname === "out.reddit.com") return "other";
  const p = u.pathname;

  if (/^\/((r|u|user)\/[^/]+\/)?comments\//.test(p)) return "thread";
  if (/^\/r\/[^/]+\/s\//.test(p)) return "thread";                       // share links -> thread
  if (/^\/(gallery\/|media|login|register|account|settings|password|verification|svc\/|api\/|prefs|message|chat|notifications)/.test(p)) return "other";

  const sub = p.match(/^\/r\/([^/]+)/);
  if (sub) {
    const name = sub[1].toLowerCase();
    const rest = p.slice(sub[0].length);
    const special = ["popular", "all", "random", "randnsfw", "friends", "mod"].includes(name);
    if (special) return s.blockFeeds ? "block" : "other";
    if (/^\/about(\/(rules|sidebar))?\/?$/i.test(rest)) return "about";
    if (/^\/wiki(\/|$)/i.test(rest)) return s.allowWiki ? "wiki" : "block";
    if (/^(\/(hot|new|top|rising|controversial|best))?\/?$/i.test(rest)) {
      if (s.subredditMode === "full" || (s.subredditAllowlist || []).includes(name)) return "subfeed";
      return s.subredditMode === "block" ? "block" : "toAbout";
    }
    // /r/x/search, /r/x/submit, ...
    if (/^\/search/i.test(rest)) return s.blockSearch ? "block" : "other";
    return s.blockFeeds ? "block" : "other";
  }

  if (/^\/(u|user)\//.test(p)) return s.blockProfiles ? "block" : "other";
  if (/^\/(search|answers)(\/|$)/.test(p)) return s.blockSearch ? "block" : "other";   // Reddit Answers = AI search
  return s.blockFeeds ? "block" : "other";                              // home, explore, news, ...
}

function toAboutUrl(href) {
  const u = new URL(href);
  return `${u.origin}/r/${u.pathname.split("/")[2]}/about/`;
}
