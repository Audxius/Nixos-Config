"use strict";

(async () => {
  const manifest = browser.runtime.getManifest();
  document.title = `${SCHEMA.title} — settings`;
  document.getElementById("title").textContent = SCHEMA.title;
  document.getElementById("version").textContent = "v" + manifest.version;
  document.getElementById("tagline").textContent = SCHEMA.tagline;
  document.getElementById("foot").textContent = SCHEMA.footer || "";

  const toast = document.getElementById("toast");
  let toastTimer;
  function flash(msg = "saved") {
    toast.textContent = msg; toast.classList.add("show");
    clearTimeout(toastTimer); toastTimer = setTimeout(() => toast.classList.remove("show"), 1100);
  }

  const root = document.getElementById("sections");
  let current = await Settings.get();

  function render() {
    root.replaceChildren();
    for (const section of SCHEMA.sections) {
      const card = UI.el("section", { class: "card" }, UI.el("h2", { text: section.title }));
      if (section.about) card.append(UI.el("p", { class: "about", text: section.about }));
      for (const f of section.fields) {
        card.append(UI.row(f, current[f.key], async v => {
          current[f.key] = v;
          await Settings.set({ [f.key]: v });
          UI.applyShowIf(root, current);
          flash();
        }));
      }
      root.append(card);
    }
    UI.applyShowIf(root, current);
  }
  render();

  // keep in sync if the popup (or another tab) changes something
  Settings.onChange(s => {
    const changed = Settings.fields.some(f => JSON.stringify(s[f.key]) !== JSON.stringify(current[f.key]));
    current = s;
    if (changed && !root.contains(document.activeElement)) render();
  });

  document.getElementById("export").addEventListener("click", async () => {
    const data = await Settings.get();
    delete data.pausedUntil;
    const blob = new Blob([JSON.stringify({ addon: SCHEMA.id, version: manifest.version, settings: data }, null, 2)], { type: "application/json" });
    const a = UI.el("a", { href: URL.createObjectURL(blob), download: `${SCHEMA.id}-settings.json` });
    document.body.append(a); a.click(); a.remove();
    flash("exported");
  });

  const file = document.getElementById("importFile");
  document.getElementById("import").addEventListener("click", () => file.click());
  file.addEventListener("change", async () => {
    try {
      const parsed = JSON.parse(await file.files[0].text());
      const incoming = parsed.settings || parsed;
      const clean = {};
      for (const f of Settings.fields) {
        if (!(f.key in incoming)) continue;
        const v = incoming[f.key];
        const ok = f.type === "toggle" ? typeof v === "boolean"
          : f.type === "range" ? typeof v === "number"
          : f.type === "select" ? v in f.options
          : f.type === "list" ? Array.isArray(v)
          : typeof v === "string";
        if (ok) clean[f.key] = v;
      }
      await Settings.set(clean);
      current = await Settings.get();
      render();
      flash(`imported ${Object.keys(clean).length} settings`);
    } catch (e) {
      flash("import failed: not a settings file");
    }
    file.value = "";
  });

  document.getElementById("reset").addEventListener("click", async () => {
    if (!confirm("Reset all settings to their defaults?")) return;
    await Settings.reset();
    current = await Settings.get();
    render();
    flash("reset to defaults");
  });
})();
