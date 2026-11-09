"use strict";
const THEME = {
  prefix: "ntr",
  siteFont: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
  pages: {
    "ntr-wiki": p => /^\/r\/[^/]+\/wiki(\/|$)/i.test(p),
    "ntr-thread": p => /\/comments\//.test(p),
  },
};
