"use strict";
const SCHEMA = themeSchema({
  id: "neon-terminal-youtube",
  title: "Neon Terminal for YouTube",
  site: "YouTube or Google LLC",
  tagline: "A dark retro-terminal theme for YouTube: monospace type, neon accents, square everything.",
  fontScale: 115,
  extraEffects: [
    { key: "videoScanlines", type: "toggle", default: false, label: "Scanlines over the video", desc: "Off keeps the video itself clean; the effect stays on the rest of the page." },
  ],
});
