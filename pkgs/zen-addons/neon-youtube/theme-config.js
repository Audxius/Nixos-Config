"use strict";
const THEME = {
  prefix: "nty",
  siteFont: '"Roboto", "Arial", sans-serif',
  videoSelector: "#movie_player",
  pages: {
    "nty-subs": p => p.startsWith("/feed/subscriptions"),
    "nty-watch": p => p.startsWith("/watch"),
  },
};
