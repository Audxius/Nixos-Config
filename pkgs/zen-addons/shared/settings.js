// Shared settings store for all four add-ons.
// Each add-on's schema.js defines `SCHEMA` before this file is loaded.
// Values live in browser.storage.local; anything not stored falls back to the schema default.
"use strict";

const Settings = (() => {
  const fields = SCHEMA.sections.flatMap(s => s.fields);
  const DEFAULTS = Object.fromEntries(fields.map(f => [f.key, f.default]));
  DEFAULTS.pausedUntil = 0;

  async function get() {
    const stored = await browser.storage.local.get(null);
    return { ...DEFAULTS, ...stored };
  }
  function set(values) { return browser.storage.local.set(values); }
  function reset() { return browser.storage.local.clear(); }

  function onChange(callback) {
    browser.storage.onChanged.addListener((changes, area) => {
      if (area === "local") get().then(callback);
    });
  }

  // enabled and not inside a "pause for N minutes" window
  function active(s) { return !!s.enabled && !(s.pausedUntil > Date.now()); }

  // Re-run `callback` when a pause expires, so pages come back without a reload.
  let pauseTimer = null;
  function watchPause(s, callback) {
    clearTimeout(pauseTimer);
    const left = (s.pausedUntil || 0) - Date.now();
    if (left > 0) pauseTimer = setTimeout(() => get().then(callback), left + 50);
  }

  return { DEFAULTS, fields, get, set, reset, onChange, active, watchPause };
})();
