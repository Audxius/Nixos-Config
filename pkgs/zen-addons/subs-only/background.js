"use strict";
browser.webRequest.onBeforeRequest.addListener(
  async details => {
    const s = await Settings.get();
    if (!Settings.active(s)) return {};
    const kind = soClassify(details.url, s);
    if (kind === "home") return { redirectUrl: soLanding(s, details.url) };
    if (kind === "block") return { redirectUrl: browser.runtime.getURL("blocked.html") + "?from=" + encodeURIComponent(details.url) };
    return {};
  },
  { urls: ["*://*.youtube.com/*"], types: ["main_frame"] },
  ["blocking"]
);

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
