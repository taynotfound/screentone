"use strict";
const root = document.documentElement, $ = id => document.getElementById(id);
const still = matchMedia("(prefers-reduced-motion: reduce)");

// Colours. The accent gets darker on light, or lighter on dark, until words in it can be read.
const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255);
const shine = c => { const [r, g, b] = c.map(v => v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
const contrast = (a, b) => { const x = shine(a), y = shine(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); };
const css = c => `rgb(${c.map(v => Math.round(v * 255)).join(" ")})`;
// Same hue and strength, only lighter or darker.
function lighter(c, by) {
  const hi = Math.max(...c), lo = Math.min(...c), l = (hi + lo) / 2, n = Math.min(0.98, Math.max(0.02, l + by));
  const scale = Math.min(n, 1 - n) / Math.min(l, 1 - l);
  return c.map(v => Math.min(1, Math.max(0, n + (v - l) * scale)));
}
const look = { light: matchMedia("(prefers-color-scheme: light)").matches, accent: "#a978ff" };
let ground, ink, accent;
function paint() {
  ground = rgb(look.light ? "#f3f2f5" : "#161618"); ink = rgb(look.light ? "#1b1b1f" : "#f2f2f2"); accent = rgb(look.accent);
  for (let i = 0; i < 40 && contrast(accent, ground) < 4.5; i++) accent = lighter(accent, look.light ? -0.02 : 0.02);
  root.classList.toggle("light", look.light);
  root.style.setProperty("--accent", css(accent));
  root.style.setProperty("--on", contrast(accent, [1, 1, 1]) > 4.5 ? "#ffffff" : "#161618");
  for (const img of document.querySelectorAll("[data-shot]")) img.src = `pictures/${img.dataset.shot}-${look.light ? "light" : "dark"}.webp`;
  document.querySelector("video").poster = `pictures/desktop-${look.light ? "light" : "dark"}.webp`;
  wake();
}
$("colours").addEventListener("change", e => { if (e.target.name === "theme") look.light = e.target.value === "light"; else look.accent = e.target.value; paint(); });
$("colours").addEventListener("submit", e => e.preventDefault());

// The wallpaper: the same shader as on the desktop (wall.frag), plus the name, set in the same grid of dots.
const FRAG = `precision highp float;
uniform float time, rise, hover, ring, P; uniform vec2 size, mouse, drop, at, words; uniform vec4 hole; uniform vec3 accent, ground, ink; uniform sampler2D name;
vec3 grey(float k) { return mix(ground, ink, k); }
float edge(float d) { return smoothstep(0.35, 0.65, 1.0 - abs(d - 0.5)); }
void main() {
  float s = P / 14.0; vec2 px = gl_FragCoord.xy; px.y = size.y - px.y;
  vec2 cell = floor(px / P), c = (cell + 0.5) * P;
  float ny = ceil(size.y / P), u = cell.x / ceil(size.x / P), y = cell.y, t = time;
  vec3 col = grey(0.10); float r = 1.1, low = (1.0 - rise) * ny * 0.6;
  float a = ny * (0.72 + 0.13 * sin(u * 5.1 + 0.6 + t * 0.11) + 0.07 * sin(u * 11.3 + 2.1 - t * 0.17)) + low;
  float b = ny * (0.60 + 0.10 * sin(u * 3.7 + 3.4 - t * 0.07) + 0.05 * sin(u * 9.1 + t * 0.12)) + low * 1.5;
  float da = y - a, db = y - b;
  if (db >= 0.5) { r = max(1.1, 2.4 - db * 0.13); col = grey(0.115); }
  float e = edge(db); r = mix(r, 2.6, e); col = mix(col, grey(0.39), e);
  if (da >= 0.5) { r = max(1.1, 4.0 - da * 0.16); col = grey(0.148); }
  e = edge(da); r = mix(r, 4.2, e); col = mix(col, accent, e);
  vec2 w = cell - at;
  if (w.x >= 0.0 && w.y >= 0.0 && w.x < words.x && w.y < words.y) {
    float lit = step(0.5, texture2D(name, (w + 0.5) / words).a) * clamp(rise * 2.2 - (w.x + w.y) / (words.x + words.y) * 1.2, 0.0, 1.0);
    r = mix(r, 5.4, lit); col = mix(col, ink, lit);
  }
  float m = hover * exp(-pow(distance(c, mouse) / (85.0 * s), 2.0));
  float k = exp(-pow((distance(c, drop) - ring * 520.0 * s) / (34.0 * s), 2.0)) * max(0.0, 1.0 - ring / 1.6);
  float glow = clamp(m * 0.8 + k, 0.0, 1.0);
  r = min(6.2, r + glow * 2.6); col = mix(col, accent, glow * 0.85);
  if (c.x > hole.x && c.x < hole.z && c.y > hole.y && c.y < hole.w) r = 0.0;
  float soft = max(0.6, 0.5 / s) ;
  float on = r > 0.0 ? 1.0 - smoothstep(r - soft, r + soft, distance(px, c) / s) : 0.0;
  gl_FragColor = vec4(mix(ground, col, on), 1.0);
}`;
const LETTERS = { S: [70, 73, 73, 73, 49], C: [62, 65, 65, 65, 34], R: [127, 9, 25, 41, 70], E: [127, 73, 73, 73, 65], N: [127, 4, 8, 16, 127], T: [1, 1, 127, 1, 1], O: [62, 65, 65, 65, 62] };
const canvas = $("hills"), gl = canvas.getContext("webgl", { antialias: false });
let U, P, at, columns, frame = 0, seen = true, began = 0, drop = [0, 0], dropped = -1e5, mouse = [0, 0], hover = 0, over = false;

// "SCREENTONE" in one row, or in two on a narrow screen.
function name(rows) {
  const lines = rows.map(row => [...row].flatMap((l, i) => i ? [0, ...LETTERS[l]] : LETTERS[l]));
  const w = Math.max(...lines.map(l => l.length)), h = rows.length * 9 - 2, bits = new Uint8Array(w * h);
  lines.forEach((l, n) => l.forEach((b, x) => { for (let y = 0; y < 7; y++) if (b >> y & 1) bits[(n * 9 + y) * w + x] = 255; }));
  gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.ALPHA, w, h, 0, gl.ALPHA, gl.UNSIGNED_BYTE, bits);
  return [w, h];
}
function place() {
  const w = canvas.clientWidth, h = canvas.clientHeight, scale = Math.min(2, devicePixelRatio || 1), narrow = w < 700;
  const rows = narrow ? ["SCREEN", "TONE"] : ["SCREENTONE"], [cols, high] = columns = name(rows);
  P = narrow ? w / (cols + 4) : Math.min(w / (cols + 10), h / 34);
  const left = narrow ? 2 : Math.max(2, Math.round(parseFloat(getComputedStyle($("colours")).right) / P));
  at = [left, narrow ? 5 : Math.max(3, Math.round(h * 0.11 / P))];
  canvas.width = Math.round(w * scale); canvas.height = Math.round(h * scale);
  gl.viewport(0, 0, canvas.width, canvas.height);
  const text = $("intro"), title = $("name");
  title.style.cssText = `left:${left * P}px;top:${at[1] * P}px;width:${cols * P}px;height:${high * P}px`;
  text.style.left = left * P + "px"; text.style.top = (at[1] + high + 3) * P + "px"; text.style.maxWidth = `min(30rem, ${w - 2 * left * P}px)`;
  const box = [text.offsetLeft - P, text.offsetTop - P, text.offsetLeft + text.offsetWidth + P, text.offsetTop + text.offsetHeight + P];
  gl.uniform4f(U.hole, ...box.map(v => v * scale)); gl.uniform2f(U.size, canvas.width, canvas.height);
  gl.uniform2f(U.words, cols, high); gl.uniform2f(U.at, ...at); gl.uniform1f(U.P, P * scale);
  U.scale = scale; wake();
}
function draw(now) {
  frame = 0;
  began ||= now;
  const t = (now - began) / 1000, k = Math.min(1, t / 2.2);
  hover += ((over ? 1 : 0) - hover) * 0.12;
  gl.uniform1f(U.rise, still.matches ? 1 : 1 - (1 - k) ** 3); gl.uniform1f(U.time, still.matches ? 0 : t); gl.uniform1f(U.hover, still.matches ? 0 : hover);
  gl.uniform1f(U.ring, still.matches ? 9 : (now - dropped) / 1000);
  gl.uniform2f(U.mouse, ...mouse.map(v => v * U.scale)); gl.uniform2f(U.drop, ...drop.map(v => v * U.scale));
  gl.uniform3f(U.accent, ...accent); gl.uniform3f(U.ground, ...ground); gl.uniform3f(U.ink, ...ink);
  gl.drawArrays(gl.TRIANGLES, 0, 3);
  if (!still.matches && seen) wake();
}
function wake() { if (U && !frame) frame = requestAnimationFrame(draw); }
function start() {
  if (!gl) return false;
  const p = gl.createProgram();
  for (const [kind, code] of [[gl.VERTEX_SHADER, "attribute vec2 p; void main() { gl_Position = vec4(p, 0.0, 1.0); }"], [gl.FRAGMENT_SHADER, FRAG]]) {
    const s = gl.createShader(kind); gl.shaderSource(s, code); gl.compileShader(s); gl.attachShader(p, s);
  }
  gl.linkProgram(p);
  if (!gl.getProgramParameter(p, gl.LINK_STATUS)) return false;
  gl.useProgram(p);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0); gl.bindAttribLocation(p, 0, "p"); gl.vertexAttribPointer(gl.getAttribLocation(p, "p"), 2, gl.FLOAT, false, 0, 0);
  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
  for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.NEAREST], [gl.TEXTURE_MAG_FILTER, gl.NEAREST], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
  U = Object.fromEntries("time rise hover ring P size mouse drop at words hole accent ground ink".split(" ").map(n => [n, gl.getUniformLocation(p, n)]));
  new ResizeObserver(place).observe(canvas);
  document.fonts.ready.then(place);
  new IntersectionObserver(([e]) => { seen = e.isIntersecting; if (seen) wake(); }).observe(canvas);
  still.addEventListener("change", wake);
  const desk = canvas.parentElement, spot = e => { const b = canvas.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top]; };
  desk.addEventListener("pointermove", e => { mouse = spot(e); over = e.pointerType === "mouse"; });
  desk.addEventListener("pointerleave", () => over = false);
  desk.addEventListener("pointerdown", e => { if (!e.target.closest("a, form")) { drop = spot(e); dropped = performance.now(); } });
  return true;
}

// Sounds: one dot each.
const player = new Audio();
for (const set of ["Wood", "Glass", "Soft", "Pixel"]) {
  const row = $("sets").insertRow();
  row.innerHTML = `<th scope="row">${set}</th>` + [["startup", "login"], ["notify", "message"], ["shutter", "camera"], ["timer", "timer"], ["error", "error"]]
    .map(([file, word]) => `<td><button type="button" data-file="${set.toLowerCase()}-${file}" aria-label="Play ${set}, ${word}"></button></td>`).join("");
}
const quiet = () => document.querySelector("#sets .on")?.classList.remove("on");
player.addEventListener("ended", quiet);
$("sets").addEventListener("click", e => {
  const b = e.target.closest("button"); if (!b) return;
  quiet(); b.classList.add("on"); player.src = `sounds/${b.dataset.file}.mp3`; player.play().catch(quiet);
});

// The film plays by itself while it is on screen, unless motion is unwanted or it was stopped by hand.
const film = document.querySelector("video");
let ours = false, stopped = false;
film.addEventListener("pause", () => { if (!ours) stopped = true; ours = false; });
film.addEventListener("play", () => stopped = false);
new IntersectionObserver(([e]) => {
  if (e.isIntersecting) { if (!still.matches && !stopped) film.play().catch(() => {}); }
  else if (!film.paused) { ours = true; film.pause(); }
}, { threshold: 0.4 }).observe(film);

$("copy").addEventListener("click", async e => {
  try { await navigator.clipboard.writeText($("commands").innerText); e.target.textContent = "Copied"; }
  catch { getSelection().selectAllChildren($("commands")); e.target.textContent = "Selected, press Ctrl+C"; }
  setTimeout(() => e.target.textContent = "Copy", 2000);
});

if (!start()) root.classList.add("no-dots");
document.querySelector(`[name=theme][value=${look.light ? "light" : "dark"}]`).checked = true;
paint();
