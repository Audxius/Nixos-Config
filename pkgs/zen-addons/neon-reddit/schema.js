"use strict";
const SCHEMA = themeSchema({
  id: "neon-terminal-reddit",
  title: "Neon Terminal for Reddit",
  site: "Reddit, Inc.",
  tagline: "A dark retro-terminal theme for Reddit: monospace type, neon accents, scanlines.",
  fontScale: 100,
  extraEffects: [
    { key: "mediaScanlines", type: "toggle", default: false, label: "Effects over images and videos", desc: "Scanlines, vignette and colour filter on pictures and videos. Off keeps media clean; the effects stay on the rest of the page." },
    { key: "prompt", type: "toggle", default: false, label: "\">\" prompt before post titles" },
  ],
});
