"use strict";
const THEME = {
  prefix: "nty",
  siteFont: '"Roboto", "Arial", sans-serif',
  hole: { selector: "#movie_player, #player-container-id", key: "videoScanlines", min: 50 },
  pages: {
    "nty-subs": p => p.startsWith("/feed/subscriptions"),
    "nty-watch": p => p.startsWith("/watch"),
  },
};
