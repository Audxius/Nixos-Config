"use strict";

(async () => {
  document.getElementById("title").textContent = SCHEMA.title;
  const quick = document.getElementById("quick");
  const stateEl = document.getElementById("state");
  let s = await Settings.get();

  const fields = (SCHEMA.popup || ["enabled"]).map(k => Settings.fields.find(f => f.key === k)).filter(Boolean);
  function renderQuick() {
    quick.replaceChildren(...fields.map(f => UI.row({ ...f, desc: null }, s[f.key], v => Settings.set({ [f.key]: v }))));
    UI.applyShowIf(quick, s);
  }

  function renderState() {
    const paused = s.pausedUntil > Date.now();
    stateEl.className = "state " + (!s.enabled ? "off" : paused ? "paused" : "on");
    stateEl.textContent = !s.enabled ? "off" : paused ? "paused" : "on";
    if (!SCHEMA.pause) return;
    const box = document.getElementById("pause");
    const label = document.getElementById("pauseLabel");
    const buttons = document.getElementById("pauseButtons");
    box.hidden = !s.enabled;
    buttons.replaceChildren();
    if (paused) {
      const until = new Date(s.pausedUntil).toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" });
      label.textContent = `Paused until ${until}`;
      const resume = UI.el("button", { text: "Resume now" });
      resume.addEventListener("click", () => Settings.set({ pausedUntil: 0 }));
      buttons.append(resume);
    } else {
      label.textContent = "Take a break (hold to confirm)";
      for (const min of SCHEMA.pause) buttons.append(holdButton(`${min} min`, () => Settings.set({ pausedUntil: Date.now() + min * 60000 })));
    }
  }

  // Deliberate friction: the pause only happens if you hold the button down.
  function holdButton(text, action) {
    const ms = 1500;
    const b = UI.el("button", { style: `--hold:${ms}ms` }, UI.el("span", { class: "fill" }), document.createTextNode(text));
    let t;
    const start = e => { e.preventDefault(); b.classList.add("holding"); t = setTimeout(() => { b.classList.remove("holding"); action(); }, ms); };
    const stop = () => { clearTimeout(t); b.classList.remove("holding"); };
    b.addEventListener("pointerdown", start);
    for (const ev of ["pointerup", "pointerleave", "pointercancel"]) b.addEventListener(ev, stop);
    b.addEventListener("keydown", e => { if ((e.key === "Enter" || e.key === " ") && !e.repeat) start(e); });
    b.addEventListener("keyup", stop);
    return b;
  }

  renderQuick(); renderState();
  Settings.onChange(n => { s = n; renderState(); UI.applyShowIf(quick, s); });
  document.getElementById("options").addEventListener("click", () => { browser.runtime.openOptionsPage(); window.close(); });
})();
