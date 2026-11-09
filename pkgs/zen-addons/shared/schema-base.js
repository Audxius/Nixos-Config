"use strict";
// Builds the settings schema for a Neon Terminal theme. Each theme's schema.js calls this.
function themeSchema({ id, title, site, tagline, fontScale, extraEffects = [] }) {
  return {
    id, title, tagline,
    footer: `${title} is not affiliated with ${site}. Pairs well with the matching focus add-on, but works on its own.`,
    popup: ["enabled", "palette"],
    sections: [
      { title: "General", fields: [
        { key: "enabled", type: "toggle", default: true, label: "Enabled", desc: `Turn off to see ${site.split(",")[0]}'s normal look.` },
      ]},
      { title: "Colours", fields: [
        { key: "palette", type: "select", default: "neon", label: "Palette", options: {
          neon: "Neon (cyan / magenta)", synthwave: "Synthwave (pink / blue)", amber: "Amber terminal",
          matrix: "Matrix green", ice: "Ice (blue / white)", mono: "Monochrome", custom: "Custom…" } },
        { key: "customBg", type: "color", default: "#05060a", label: "Background", showIf: { palette: "custom" } },
        { key: "customC1", type: "color", default: "#00e5ff", label: "Primary accent", desc: "Lines, links, highlights.", showIf: { palette: "custom" } },
        { key: "customC2", type: "color", default: "#ff2a6d", label: "Secondary accent", desc: "Headings, votes, important buttons.", showIf: { palette: "custom" } },
        { key: "customC3", type: "color", default: "#ffb000", label: "Highlight", desc: "Channel / community names.", showIf: { palette: "custom" } },
      ]},
      { title: "Text", fields: [
        { key: "font", type: "select", default: "jetbrains", label: "Font", options: {
          jetbrains: "JetBrains Mono (falls back to any installed mono font)", system: "System monospace", site: "Keep the site's font" } },
        { key: "fontScale", type: "range", default: fontScale, min: 85, max: 140, step: 5, unit: "%", label: "Text size" },
      ]},
      { title: "Effects", fields: [
        { key: "scanlines", type: "toggle", default: true, label: "Scanlines" },
        { key: "scanlineStrength", type: "range", default: 50, min: 10, max: 100, step: 5, unit: "%", label: "Scanline strength", showIf: { scanlines: true } },
        ...extraEffects,
        { key: "grid", type: "toggle", default: true, label: "Grid background" },
        { key: "vignette", type: "toggle", default: true, label: "Vignette (dark edges)" },
        { key: "glow", type: "toggle", default: true, label: "Neon glow", desc: "Glowing text and outlines." },
        { key: "square", type: "toggle", default: true, label: "Square corners" },
        { key: "labels", type: "toggle", default: true, label: "Terminal labels", desc: "\"// COMMENTS\" headings, [ brackets ] and corner marks." },
      ]},
    ],
  };
}
