"use strict";
const THEME = {
  prefix: "ntr",
  // images, videos, galleries and embeds in posts, comments and the lightbox (avatars/icons are below `min`)
  hole: { selector: "shreddit-post img, shreddit-comment img, shreddit-media-lightbox img, shreddit-player, shreddit-player-2, gallery-carousel, shreddit-embed, shreddit-aspect-ratio, video, iframe, .media-preview img, .preview-img, .media-lightbox-img", key: "mediaScanlines", min: 64 },
  siteFont: '-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
  pages: {
    "ntr-wiki": p => /^\/r\/[^/]+\/wiki(\/|$)/i.test(p),
    "ntr-thread": p => /\/comments\//.test(p),
  },
};
