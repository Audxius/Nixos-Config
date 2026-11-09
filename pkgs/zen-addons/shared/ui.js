// Renders schema fields into form rows. Used by the options page and the popup.
// DOM is built with createElement/textContent only (no innerHTML).
"use strict";

const UI = (() => {
  function el(tag, props = {}, ...children) {
    const e = document.createElement(tag);
    for (const [k, v] of Object.entries(props)) {
      if (k === "class") e.className = v;
      else if (k === "text") e.textContent = v;
      else if (k in e) e[k] = v;
      else e.setAttribute(k, v);
    }
    for (const c of children) if (c) e.append(c);
    return e;
  }

  function control(field, value, onInput) {
    const id = "f-" + field.key;
    switch (field.type) {
      case "toggle": {
        const input = el("input", { type: "checkbox", id, checked: !!value });
        input.addEventListener("change", () => onInput(input.checked));
        return el("span", { class: "switch" }, input, el("span", { class: "track" }));
      }
      case "select": {
        const sel = el("select", { id });
        for (const [v, label] of Object.entries(field.options)) sel.append(el("option", { value: v, text: label }));
        sel.value = value;
        sel.addEventListener("change", () => onInput(sel.value));
        return sel;
      }
      case "range": {
        const out = el("output", { text: fmt(field, value) });
        const input = el("input", { type: "range", id, min: field.min, max: field.max, step: field.step || 1, value });
        input.addEventListener("input", () => { out.textContent = fmt(field, input.value); onInput(Number(input.value)); });
        return el("span", { class: "range" }, input, out);
      }
      case "color": {
        const input = el("input", { type: "color", id, value });
        input.addEventListener("input", () => onInput(input.value));
        return input;
      }
      case "text": {
        const input = el("input", { type: "text", id, value, placeholder: field.placeholder || "", maxLength: 200 });
        input.addEventListener("input", debounce(() => onInput(input.value), 300));
        return input;
      }
      case "list": {
        const ta = el("textarea", { id, placeholder: field.placeholder || "", spellcheck: false });
        ta.value = (value || []).join("\n");
        ta.addEventListener("input", debounce(() => onInput(parseList(ta.value)), 400));
        return ta;
      }
    }
    return el("span", { text: "?" });
  }

  function fmt(field, v) { return field.unit ? `${v}${field.unit}` : String(v); }
  function parseList(text) {
    return [...new Set(text.split(/[\s,]+/).map(s => s.trim().replace(/^\/?r\//i, "").toLowerCase()).filter(Boolean))];
  }
  function debounce(fn, ms) { let t; return (...a) => { clearTimeout(t); t = setTimeout(() => fn(...a), ms); }; }

  function row(field, value, onInput) {
    const wide = field.type === "list" || field.type === "text";
    const r = el("div", { class: "row" + (wide ? " wide" : ""), "data-key": field.key });
    r.append(el("label", { class: "name", htmlFor: "f-" + field.key, text: field.label }));
    if (!wide) r.append(control(field, value, onInput));
    if (field.desc) r.append(el("div", { class: "desc", text: field.desc }));
    if (wide) r.append(control(field, value, onInput));
    return r;
  }

  // show/hide rows whose `showIf` depends on another field
  function applyShowIf(root, s) {
    for (const f of Settings.fields) {
      if (!f.showIf) continue;
      const r = root.querySelector(`.row[data-key="${f.key}"]`);
      if (!r) continue;
      const [k, v] = Object.entries(f.showIf)[0];
      r.classList.toggle("hidden", s[k] !== v);
    }
  }

  return { el, row, applyShowIf };
})();
