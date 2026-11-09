"use strict";
const SCHEMA = themeSchema({
  id: "neon-terminal-reddit",
  title: "Neon Terminal for Reddit",
  site: "Reddit, Inc.",
  tagline: "A dark retro-terminal theme for Reddit: monospace type, neon accents, scanlines.",
  fontScale: 100,
  extraEffects: [
    { key: "prompt", type: "toggle", default: false, label: "\">\" prompt before post titles" },
  ],
});
