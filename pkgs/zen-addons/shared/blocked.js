"use strict";
(async () => {
  const from = new URLSearchParams(location.search).get("from") || "";
  let target = "feed";
  try { const u = new URL(from); target = u.hostname.replace(/^www\./, "") + u.pathname.replace(/\/$/, ""); } catch {}
  document.getElementById("target").textContent = target;
  const s = await Settings.get();
  document.getElementById("msg").textContent = s.blockedMessage || SCHEMA.sections.flatMap(x => x.fields).find(f => f.key === "blockedMessage")?.default || "blocked.";
  if (SCHEMA.backLink) {
    const a = document.getElementById("back");
    a.href = typeof SCHEMA.backLink.href === "function" ? SCHEMA.backLink.href(s) : SCHEMA.backLink.href;
    a.textContent = SCHEMA.backLink.label;
    document.getElementById("backLine").hidden = false;
  }
  document.title = "// blocked: " + target;
})();
