"use strict";
const SCHEMA = {
  id: "thread-only",
  title: "Thread Only",
  tagline: "Reddit, minus the feed. Read the thread you came for, then leave.",
  footer: "Thread Only is not affiliated with Reddit, Inc.",
  popup: ["enabled"],
  pause: [5, 15, 60],
  sections: [
    {
      title: "General",
      fields: [
        { key: "enabled", type: "toggle", default: true, label: "Enabled", desc: "Master switch. Turn off to use Reddit normally." },
      ],
    },
    {
      title: "Blocking",
      about: "Blocked pages show a short notice instead of the page.",
      fields: [
        { key: "blockFeeds", type: "toggle", default: true, label: "Block feeds", desc: "Home, Popular, All, Explore and News." },
        { key: "subredditMode", type: "select", default: "about", label: "Subreddit pages",
          options: { about: "Show only the About page", block: "Block completely", full: "Allow the full feed" },
          desc: "The About page keeps the description, rules and sidebar links (megathreads, guides)." },
        { key: "subredditAllowlist", type: "list", default: [], label: "Always allow these subreddit feeds",
          placeholder: "one per line, e.g.\nNixOS\nlinux", desc: "Exceptions that keep their full feed." },
        { key: "allowWiki", type: "toggle", default: true, label: "Allow subreddit wikis", desc: "Megathreads and guides usually live here." },
        { key: "blockProfiles", type: "toggle", default: true, label: "Block user profiles" },
        { key: "blockSearch", type: "toggle", default: true, label: "Block Reddit search", desc: "Includes Reddit Answers. Use your search engine instead." },
        { key: "deadLinks", type: "toggle", default: true, label: "Disable links to blocked pages", desc: "They become plain text instead of clickable." },
      ],
    },
    {
      title: "Thread page",
      fields: [
        { key: "hideHeader", type: "toggle", default: true, label: "Hide top bar", desc: "Logo, search box and trending searches." },
        { key: "hideLeftNav", type: "toggle", default: true, label: "Hide left navigation" },
        { key: "hideRightRail", type: "toggle", default: true, label: "Hide right sidebar", desc: "Related posts and \"People also ask\"." },
        { key: "hideRecommendations", type: "toggle", default: true, label: "Hide recommendations", desc: "\"More posts you may like\", \"People also ask\", top, related and trending posts, on desktop and phones." },
        { key: "hideAds", type: "toggle", default: true, label: "Hide promoted posts and ads" },
        { key: "hideJoin", type: "toggle", default: true, label: "Hide Join and Create Post buttons" },
        { key: "hideCommentSearch", type: "toggle", default: true, label: "Hide comment search box" },
        { key: "hideOneTap", type: "toggle", default: true, label: "Hide sign-in and \"open in app\" popups" },
      ],
    },
    {
      title: "Layout",
      fields: [
        { key: "centerLayout", type: "toggle", default: true, label: "Center the page", desc: "Removes the empty columns left by hidden sidebars." },
        { key: "contentWidth", type: "range", default: 1100, min: 700, max: 1600, step: 50, unit: "px", label: "Content width", showIf: { centerLayout: true } },
      ],
    },
    {
      title: "Blocked page",
      fields: [
        { key: "blockedMessage", type: "text", default: "feeds are offline. threads only.", label: "Message", placeholder: "feeds are offline. threads only." },
      ],
    },
  ],
};
