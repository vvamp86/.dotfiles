// Live editor for compare.html. The color math mirrors oklch.py and generate.py.
const lin = u => u <= 0.04045 ? u / 12.92 : ((u + 0.055) / 1.055) ** 2.4;
const rgb = h => [1, 3, 5].map(i => lin(parseInt(h.slice(i, i + 2), 16) / 255));
function toLab(h) {
  const [r, g, b] = rgb(h);
  const l = Math.cbrt(0.4122 * r + 0.5363 * g + 0.0514 * b);
  const m = Math.cbrt(0.2119 * r + 0.6807 * g + 0.1074 * b);
  const s = Math.cbrt(0.0883 * r + 0.2817 * g + 0.6300 * b);
  return [0.2105 * l + 0.7936 * m - 0.0041 * s,
          1.9780 * l - 2.4286 * m + 0.4506 * s,
          0.0259 * l + 0.7828 * m - 0.8087 * s];
}
function linearRgb(L, a, b) {
  const l = (L + 0.3963 * a + 0.2158 * b) ** 3;
  const m = (L - 0.1056 * a - 0.0639 * b) ** 3;
  const s = (L - 0.0895 * a - 1.2915 * b) ** 3;
  return [4.0767 * l - 3.3077 * m + 0.2310 * s,
          -1.2684 * l + 2.6098 * m - 0.3413 * s,
          -0.0042 * l - 0.7034 * m + 1.7076 * s];
}
const fits = c => c.every(u => u >= -0.0005 && u <= 1.0005);
function fromLab(L, a, b) {
  L = Math.min(Math.max(L, 0), 1);
  let c = linearRgb(L, a, b);
  if (!fits(c)) {
    let lo = 0, hi = 1;
    for (let i = 0; i < 20; i++) {
      const k = (lo + hi) / 2;
      if (fits(linearRgb(L, a * k, b * k))) lo = k; else hi = k;
    }
    c = linearRgb(L, a * lo, b * lo);
  }
  return "#" + c.map(u => {
    u = Math.min(Math.max(u, 0), 1);
    u = u <= 0.0031308 ? 12.92 * u : 1.055 * u ** (1 / 2.4) - 0.055;
    return Math.round(u * 255).toString(16).padStart(2, "0");
  }).join("");
}
function contrast(a, b) {
  const lum = h => { const [r, g, b] = rgb(h); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
  const [hi, lo] = [lum(a), lum(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}
const setLightness = (color, L) => { const [, a, b] = toLab(color); return fromLab(L, a, b); };
function readable(color, bg) {
  let L = toLab(color)[0], out = color;
  while (contrast(out, bg) < 4.5 && L > 0) { L -= 0.005; out = setLightness(color, L); }
  return out;
}

function generate(spec, mode) {
  const rules = DATA.rules[mode], dark = spec.dark, block = spec[mode] || {};
  const bg = block.background || setLightness(dark.foreground, 0.955);
  const fg = block.foreground || setLightness(dark.background, 0.33);
  const hues = {};
  for (const [name, value] of Object.entries({...spec.colors, ...spec.custom}))
    hues[name] = mode === "light" ? block[name] || readable(value, bg) : block[name] || value;
  const colors = {};
  const x = toLab(bg), y = toLab(fg);
  for (const [name, t] of Object.entries(rules.neutrals))
    colors[name] = fromLab(...x.map((v, i) => v + (y[i] - v) * t));
  for (const [hue, value] of Object.entries(hues)) {
    colors[hue] = value.toLowerCase();
    const [L, a, b] = toLab(value);
    for (const [suffix, [dL, chroma]] of Object.entries(rules.variants)) {
      const C = Math.hypot(a, b) * chroma, h = Math.atan2(b, a);
      colors[`${hue}_${suffix}`] = fromLab(L + dL, C * Math.cos(h), C * Math.sin(h));
    }
  }
  const {ui, ui_light, ...apps} = DATA.theme;
  const roles = {...ui, ...(mode === "light" ? ui_light : {}), ...(block.ui || {})};
  const settings = {};
  const look = key => { for (let i = 0; i < 20 && !(key in colors); i++) key = roles[key]; return colors[key]; };
  const walk = (node, path) => {
    if (typeof node === "string") settings[path] = look(node);
    else for (const [k, v] of Object.entries(node)) walk(v, path ? `${path}.${k}` : k);
  };
  walk({ui: roles, ...apps}, "");
  return {bg, fg, hues, colors, settings};
}

if (typeof document !== "undefined") {
  const $ = id => document.getElementById(id);
  const specs = structuredClone(DATA.specs);
  const ink = c => contrast(c, "#000000") > contrast(c, "#ffffff") ? "#000" : "#fff";
  const chip = (s, fg, bg, text) => `<span style="color:${s[fg]};background:${s[bg]}">${text}</span>`;

  function set(name, value) {   // value === null resets to the file's value
    const spec = specs[$("theme").value], saved = DATA.specs[$("theme").value], mode = $("mode").value;
    let target = spec, source = saved, key = name;
    if (mode === "light") { target = spec.light ||= {}; source = saved.light || {}; }
    else if (name === "background" || name === "foreground") { target = spec.dark; source = saved.dark; }
    else { const g = name in spec.colors ? "colors" : "custom"; target = spec[g]; source = saved[g]; }
    if (value !== null) target[key] = value.toLowerCase();
    else if (key in source) target[key] = source[key];
    else delete target[key];
    render();
  }

  function yaml(node, pad = "") {
    return Object.entries(node).map(([k, v]) => typeof v === "object"
      ? `${pad}${k}:\n${yaml(v, pad + "  ")}`
      : `${pad}${k}: ${v.startsWith("#") ? `"${v}"` : v}\n`).join("");
  }

  function render() {
    const name = $("theme").value, mode = $("mode").value;
    const now = generate(specs[name], mode), before = generate(DATA.specs[name], mode);
    const picks = {background: now.bg, foreground: now.fg, ...now.hues};
    $("picks").innerHTML = Object.entries(picks).map(([k, v]) => {
      const old = {background: before.bg, foreground: before.fg, ...before.hues}[k];
      return `<label>${k}<input type="color" data-key="${k}" value="${v.toLowerCase()}">
        <input type="text" data-key="${k}" value="${v.toLowerCase()}" size="7">
        ${v.toLowerCase() !== old.toLowerCase() ? `<button data-reset="${k}" title="was ${old}">reset</button>` : ""}</label>`;
    }).join("");
    const s = now.settings;
    const hues = Object.keys(now.hues), suffixes = ["", ...Object.keys(DATA.rules[mode].variants).map(x => "_" + x)];
    const cell = (k) => `<td style="background:${now.colors[k]};color:${ink(now.colors[k])}">${k}<br>${now.colors[k]}</td>`;
    $("grid").innerHTML = "<table><tr>" + Object.keys(DATA.rules[mode].neutrals).map(cell).join("") + "</tr></table><table>" +
      hues.map(h => "<tr>" + suffixes.map(x => cell(h + x)).join("") + "</tr>").join("") + "</table>";
    $("mock").innerHTML = [
      ["waybar.workspaces.focused_foreground|waybar.workspaces.focused_background|1",
       "waybar.workspaces.foreground|waybar.workspaces.hover|2",
       ...["cpu", "memory", "backlight", "disk", "battery", "clock", "launcher"].map(k => `waybar.${k}|waybar.background|${k}`)],
      ["rofi.foreground|rofi.background|rofi item", "rofi.selected_foreground|rofi.selected_background|selected",
       "rofi.urgent_foreground|rofi.background|urgent", "rofi.active|rofi.background|active"],
      Object.keys(DATA.theme.alacritty.normal).map(k => `alacritty.normal.${k}|alacritty.primary_background|${k}`),
      ["mako.text|mako.background|mako notification"],
    ].map(row => "<p>" + row.map(x => chip(s, ...x.split("|"))).join(" ") + "</p>").join("");
    $("contrast").innerHTML = "<table><tr><th>pair<th>saved<th>edited</tr>" + DATA.pairs.map(([f, b]) =>
      `<tr><th>${f} on ${b.split(".").pop()}` + [before.settings, s].map(v => {
        const r = contrast(v[f], v[b]);
        return `<td style="color:${v[f]};background:${v[b]}">Sample ${r.toFixed(1)}${r < 3 ? " ✗" : r < 4.5 ? " ⚠" : ""}`;
      }).join("")).join("") + "</table>";
    $("out").value = yaml(specs[name]);
    $("file").textContent = `palettes/${name}.yaml`;
  }

  $("theme").innerHTML = Object.keys(specs).map(n => `<option>${n}</option>`).join("");
  $("theme").value = DATA.current[0];
  $("mode").value = DATA.current[1];
  $("theme").onchange = $("mode").onchange = render;
  $("picks").addEventListener("change", e => {
    const v = e.target.value.trim();
    if (/^#[0-9a-fA-F]{6}$/.test(v)) set(e.target.dataset.key, v); else render();
  });
  $("picks").addEventListener("click", e => {
    if (e.target.dataset.reset) { e.preventDefault(); set(e.target.dataset.reset, null); }
  });
  $("copy").onclick = () => { $("out").select(); document.execCommand("copy"); };
  render();
}
if (typeof module !== "undefined") module.exports = {generate};
