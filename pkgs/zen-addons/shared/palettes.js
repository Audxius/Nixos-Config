// Colour palettes shared by the two Neon Terminal themes.
// c1 = primary accent (lines, links), c2 = secondary (headings, votes), c3 = highlight (names),
// c4 = success/usernames, c5 = visited links.
"use strict";

const PALETTES = {
  neon: {
    label: "Neon (cyan / magenta)",
    bg: "#05060a", panel: "#0b0e15", panel2: "#11151f",
    text: "#c3d3e2", strong: "#eaf7ff", dim: "#5f7389",
    c1: "#00e5ff", c2: "#ff2a6d", c3: "#ffb000", c4: "#3dff8a", c5: "#9d7bff",
  },
  synthwave: {
    label: "Synthwave (pink / blue)",
    bg: "#0d0221", panel: "#160634", panel2: "#1f0b45",
    text: "#d9c8f5", strong: "#fdf2ff", dim: "#7a64a8",
    c1: "#01cdfe", c2: "#ff71ce", c3: "#fffb96", c4: "#05ffa1", c5: "#b967ff",
  },
  amber: {
    label: "Amber terminal",
    bg: "#0a0702", panel: "#140e05", panel2: "#1c1408",
    text: "#e6cfa0", strong: "#fff3d6", dim: "#8a7550",
    c1: "#ffb000", c2: "#ff6a1f", c3: "#ffd479", c4: "#c8ff6b", c5: "#e0a96d",
  },
  matrix: {
    label: "Matrix green",
    bg: "#020803", panel: "#06120a", panel2: "#0a1a0f",
    text: "#b6e8bf", strong: "#e8ffec", dim: "#4f7a58",
    c1: "#39ff14", c2: "#00ffa3", c3: "#d4ff3a", c4: "#7dffb0", c5: "#5fd4a0",
  },
  ice: {
    label: "Ice (blue / white)",
    bg: "#04070d", panel: "#0a1120", panel2: "#101a2e",
    text: "#c7d6ea", strong: "#f2f7ff", dim: "#5d7091",
    c1: "#6ab8ff", c2: "#c4e0ff", c3: "#8ff0ff", c4: "#7dffd8", c5: "#a99cff",
  },
  mono: {
    label: "Monochrome",
    bg: "#050505", panel: "#0e0e0e", panel2: "#161616",
    text: "#c8c8c8", strong: "#f5f5f5", dim: "#6e6e6e",
    c1: "#e6e6e6", c2: "#ffffff", c3: "#bdbdbd", c4: "#d9d9d9", c5: "#9a9a9a",
  },
};

const FONTS = {
  jetbrains: '"Neon Terminal Mono", "JetBrainsMono Nerd Font", "JetBrainsMono NF", "JetBrains Mono", "Fira Code", Hack, "DejaVu Sans Mono", ui-monospace, monospace',
  system: 'ui-monospace, "SF Mono", Menlo, Consolas, "DejaVu Sans Mono", monospace',
  // "site" is filled in per theme (Reddit / YouTube default UI font)
};

// Build the CSS custom properties for the chosen palette (+ custom colours).
function paletteVars(s, siteFont) {
  const base = PALETTES[s.palette] || PALETTES.neon;
  const p = { ...base };
  if (s.palette === "custom") {
    Object.assign(p, PALETTES.neon, {
      bg: s.customBg, c1: s.customC1, c2: s.customC2, c3: s.customC3,
    });
  }
  const font = s.font === "site" ? siteFont : (FONTS[s.font] || FONTS.jetbrains);
  return [
    `--nt-bg:${p.bg}`, `--nt-panel:${p.panel}`, `--nt-panel-2:${p.panel2}`,
    `--nt-text:${p.text}`, `--nt-strong:${p.strong}`, `--nt-dim:${p.dim}`,
    `--nt-c1:${p.c1}`, `--nt-c2:${p.c2}`, `--nt-c3:${p.c3}`, `--nt-c4:${p.c4}`, `--nt-c5:${p.c5}`,
    `--nt-font:${font}`,
    `--nt-scale:${(Number(s.fontScale) || 100) / 100}`,
    `--nt-scan:${(Number(s.scanlineStrength) || 0) / 100}`,
  ].join(";");
}
