"use strict";
// Full page loads: blocked pages never reach Reddit; subreddit feeds become their About page.
browser.webRequest.onBeforeRequest.addListener(
  async details => {
    const s = await Settings.get();
    if (!Settings.active(s)) return {};
    const kind = toClassify(details.url, s);
    if (kind === "block") return { redirectUrl: browser.runtime.getURL("blocked.html") + "?from=" + encodeURIComponent(details.url) };
    if (kind === "toAbout") return { redirectUrl: toAboutUrl(details.url) };
    return {};
  },
  { urls: ["*://*.reddit.com/*"], types: ["main_frame"] },
  ["blocking"]
);

// Toolbar badge: show when paused / off.
async function badge() {
  const s = await Settings.get();
  const paused = s.enabled && s.pausedUntil > Date.now();
  browser.browserAction.setBadgeBackgroundColor({ color: paused ? "#ffb000" : "#ff2a6d" });
  browser.browserAction.setBadgeText({ text: !s.enabled ? "off" : paused ? "II" : "" });
  Settings.watchPause(s, badge);
}
badge();
Settings.onChange(badge);

browser.runtime.onInstalled.addListener(d => { if (d.reason === "install") browser.runtime.openOptionsPage(); });
