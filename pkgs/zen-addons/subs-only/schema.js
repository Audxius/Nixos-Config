"use strict";
const SCHEMA = {
  id: "subs-only",
  title: "Subs Only",
  tagline: "YouTube without the algorithm. Your subscriptions, newest first. No Shorts, no home feed.",
  footer: "Subs Only is not affiliated with YouTube or Google LLC.",
  popup: ["enabled"],
  pause: [5, 15, 60],
  backLink: { label: "~/subscriptions", href: "https://www.youtube.com/feed/subscriptions" },
  sections: [
    {
      title: "General",
      fields: [
        { key: "enabled", type: "toggle", default: true, label: "Enabled", desc: "Master switch. Turn off to use YouTube normally." },
      ],
    },
    {
      title: "Landing & blocking",
      fields: [
        { key: "homeRedirect", type: "select", default: "subscriptions", label: "Home page opens",
          options: { subscriptions: "Subscriptions", you: "You (library)", history: "History", watchlater: "Watch later", off: "Home (don't redirect)" } },
        { key: "blockShorts", type: "toggle", default: true, label: "Block Shorts pages", desc: "Opening a Short shows a notice instead." },
        { key: "hideShorts", type: "toggle", default: true, label: "Hide Shorts everywhere", desc: "Shelves, Shorts videos in lists, the Shorts tab and filter chips." },
        { key: "blockExplore", type: "toggle", default: true, label: "Block Trending / Explore" },
      ],
    },
    {
      title: "Subscriptions",
      fields: [
        { key: "subsChronological", type: "toggle", default: true, label: "Newest first only", desc: "Hides \"Most relevant\" and other shelves above the chronological grid." },
        { key: "gridColumns", type: "range", default: 3, min: 2, max: 6, step: 1, unit: " per row", label: "Videos per row", desc: "Applies to subscriptions, channel pages and other video grids. Narrow windows use fewer." },
      ],
    },
    {
      title: "Watch page",
      fields: [
        { key: "hideSuggestions", type: "toggle", default: true, label: "Hide suggested videos", desc: "Below and beside the video, and \"People also watched\" shelves in search. Playlists keep their panel." },
        { key: "fullWidthWatch", type: "toggle", default: true, label: "Full-width video and comments", showIf: { hideSuggestions: true } },
        { key: "hideEndscreen", type: "toggle", default: true, label: "Hide end screen and in-video suggestions" },
        { key: "hideComments", type: "toggle", default: false, label: "Hide comments" },
        { key: "hideLiveChat", type: "toggle", default: false, label: "Hide live chat" },
      ],
    },
    {
      title: "Navigation",
      fields: [
        { key: "topNav", type: "toggle", default: true, label: "Replace the sidebar with two top links", desc: "[ subscriptions ] [ you ] next to the search box. On phones the bottom tab bar is kept, minus Home and Shorts." },
        { key: "hideLogo", type: "toggle", default: true, label: "Hide the YouTube logo", desc: "When shown, it links to your landing page instead of Home." },
        { key: "hideAccountChrome", type: "toggle", default: true, label: "Hide notifications, avatar and Create button" },
        { key: "hideMemberships", type: "toggle", default: true, label: "Hide channel memberships (Join)" },
        { key: "hideVoiceAI", type: "toggle", default: true, label: "Hide voice search and AI button" },
      ],
    },
    {
      title: "Feeds",
      fields: [
        { key: "noHoverPreview", type: "toggle", default: true, label: "Disable hover previews", desc: "Thumbnails don't start playing when the mouse rests on them (desktop)." },
      ],
    },
    {
      title: "Blocked page",
      fields: [
        { key: "blockedMessage", type: "text", default: "shorts are offline.", label: "Message", placeholder: "shorts are offline." },
      ],
    },
  ],
};
