// Draws the open book of the journal window and writes it as the game's own
// texture files:
//   Textures/BookLeft.blp, Textures/BookRight.blp   the two halves of the book
//   Textures/Slip.blp                               a slip of the same paper, for the notice
//   Textures/Fade.blp                               a white strip, faded at both ends
//   Textures/Close.blp                              a thin white cross
// Everything is computed from noise: there is no source image, and no game art.
// The result is the same on every run.
//
// Usage: node tools/render-book.js [preview.png [slip.png]]
//   With a file name, the book as the game will show it (read back from the
//   compressed data) is also saved as a PNG, and with a second one the slip.
const fs = require('fs'), path = require('path'), zlib = require('zlib');

// The book is drawn in the window's own units. Journal.lua has the same size.
const BOOK_W = 800, BOOK_H = 560;
const TEX = 1024; // each half fills one square texture
// So is the slip of paper, for Notice.lua.
const SLIP_W = 340, SLIP_H = 85;

const hash = (x, y, s) => { let h = Math.imul(x, 374761393) ^ Math.imul(y, 668265263) ^ Math.imul(s, 2147483647 ^ 0x5bd1e995); h = Math.imul(h ^ (h >>> 13), 1274126177); h ^= h >>> 16; h = Math.imul(h, 0x85ebca6b); return ((h ^ (h >>> 13)) >>> 0) / 4294967296; };
const sm = (t) => t * t * (3 - 2 * t), mix = (a, b, t) => a + (b - a) * t, cl = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const step = (a, b, x) => sm(cl((x - a) / (b - a)));
function vn(x, y, s) { const i = Math.floor(x), j = Math.floor(y), u = sm(x - i), v = sm(y - j); return mix(mix(hash(i, j, s), hash(i + 1, j, s), u), mix(hash(i, j + 1, s), hash(i + 1, j + 1, s), u), v); }
function fbm(x, y, s, o) { let a = .5, t = 0, n = 0; for (let k = 0; k < o; k++) { t += a * vn(x, y, s + k); n += a; a *= .5; x = x * 2.03 + 11.3; y = y * 2.03 + 7.7; } return t / n; }
function worley(x, y, s) { const i = Math.floor(x), j = Math.floor(y); let a = 9, b = 9; for (let p = -1; p < 2; p++) for (let q = -1; q < 2; q++) { const dx = i + p + hash(i + p, j + q, s) - x, dy = j + q + hash(i + p, j + q, s + 9) - y, d = Math.sqrt(dx * dx + dy * dy); if (d < a) { b = a; a = d; } else if (d < b) b = d; } return b - a; }
// distance inside a rounded rectangle (positive inside)
function box(x, y, x0, y0, x1, y1, r) { const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, qx = Math.abs(x - cx) - (x1 - x0) / 2 + r, qy = Math.abs(y - cy) - (y1 - y0) / 2 + r; return -(Math.hypot(Math.max(qx, 0), Math.max(qy, 0)) + Math.min(Math.max(qx, qy), 0) - r); }
const cover = [12, 10, 788, 544], cx = 400;
const px0 = 43, px1 = 757, py0 = 33, py1 = 514, block = 8; // page area and the thickness of the page block
function leatherH(x, y) {
  const wx = x + 5 * fbm(x / 22, y / 22, 70, 2), wy = y + 5 * fbm(x / 22, y / 22, 75, 2);
  const grain = Math.min(worley(wx / 3.1, wy / 3.1, 5), .34) * 1.5 + Math.min(worley(wx / 1.5, wy / 1.5, 25), .3) * .5;
  const d = box(x, y, ...cover, 11);
  const edge = 7 * step(0, 8, d);                        // the turned-in edge
  const line = -1.5 * Math.exp(-Math.pow((d - 11.5) / .9, 2)) - .8 * Math.exp(-Math.pow((d - 14.6) / .6, 2)); // tooled lines
  const spine = -2.2 * Math.exp(-Math.pow((Math.abs(x - cx) - 17) / 3.5, 2)); // the hinge on both sides of the spine
  return grain * (line < -.4 ? .45 : 1) + edge + line + spine;
}
// the top and bottom of the paper dip towards the fold
const curve = (d) => 7 * Math.exp(-d / 30) - 2.2 * Math.exp(-Math.pow((d - 95) / 80, 2));

// The color of the book at a point, as [red, green, blue, opacity], 0 to 255.
function book(x, y) {
  let r = 0, g = 0, b = 0, a = 0;
  const dc = box(x, y, ...cover, 11), ds = box(x, y - 5, ...cover, 14);
  a = .55 * step(-12, 10, ds);                          // soft shadow under the book
  if (dc > -.5) {
    const h = leatherH(x, y), e = .5, nx = (leatherH(x + e, y) - h) / e, ny = (leatherH(x, y + e) - h) / e;
    const n = 1 / Math.hypot(nx, ny, 1.9), L = (-nx * -.42 + -ny * -.62) * n + .66 * 1.9 * n;
    const wear = fbm(x / 60, y / 60, 90, 4), rub = (1 - step(1, 9, dc)) * .28 * step(.45, .7, fbm(x / 30, y / 30, 95, 3));
    const lum = .34 + 1.02 * cl(L) + .16 * (wear - .5) + .2 * Math.pow(cl(L), 14);
    const c = [mix(82, 122, rub), mix(44, 76, rub), mix(27, 46, rub)];
    const vig = .82 + .18 * step(0, 340, Math.min(x, 800 - x) + y * .35);
    r = c[0] * lum * vig; g = c[1] * lum * vig; b = c[2] * lum * vig;
    const al = cl(dc + .5); a = Math.max(a, al) ; if (al < 1) { r *= al; g *= al; b *= al; }
  }
  const left = x < cx, d = Math.abs(x - cx), cv = curve(d), top = py0 + cv, bot = py1 + cv * .55;
  const out = left ? px0 - x : x - px1;                  // how far outside the top sheet
  const under = y - bot;
  // shadow of the page block on the leather
  const sh = box(x, y - 3, px0 - block, py0, px1 + block, py1 + block * .8, 3);
  if (dc > 0 && sh > -9) { const k = 1 - .62 * step(-9, 2, sh); r *= k; g *= k; b *= k; }
  // the page block: sheets stacked under the top one
  const ragged = .5 * (vn(y / 2.2, 3, 41) - .5), bx = out > 0 ? Math.max(out + ragged, .001) : out;
  const inSide = bx > 0 && bx < block && y > top + bx * .55 && y < bot + bx * .75;
  const inBottom = under > 0 && under < block * .75 && bx < under * 1.34 ;
  if (inSide || inBottom) {
    const t = inBottom && !(inSide && bx > under) ? under / .75 : bx, along = inBottom && under / .75 >= bx ? x : y;
    const sheet = Math.sin(t * 4.6 + 1.1 * fbm(along / 46, t * .5, 50, 2)) * .5 + .5;
    const lum = (.86 - .035 * t) * (.8 + .2 * sheet) * (.94 + .12 * vn(along / 3, t * 2.2, 55)) * (inBottom && under / .75 >= bx ? .86 : left ? 1 : .93) * (1 - .55 * Math.exp(-d / 7));
    r = 226 * lum; g = 194 * lum; b = 142 * lum; a = 1;
  }
  if (out <= 0 && y >= top && y <= bot) {
    const de = Math.min(-out, y - top, bot - y), q = left ? 0 : 200;
    const cloud = fbm(x / 95 + q, y / 95, 10, 5), mott = fbm(x / 17 + q, y / 17, 20, 4);
    const fibre = vn(x * 1.1 + 14 * vn(y / 9, x / 40, 33), y * 2.6, 30) - .5, grain = hash(Math.round(x * 2), Math.round(y * 2), 3) - .5;
    const age = Math.exp(-de / 11) * (.10 + .85 * fbm(x / 26 + q, y / 26, 60, 4));   // darker, uneven edges
    const spot = step(.765, .84, fbm(x / 7 + q, y / 7, 80, 3)) * step(.5, .64, cloud);
    let c = [233, 217, 180];
    const brown = cl(age * .72 + .16 * (cloud - .5) * 2 + spot * .12);
    c = [mix(c[0], 172, brown), mix(c[1], 132, brown), mix(c[2], 80, brown)];
    // light over the curved sheet: it turns down into the fold
    const fold = left ? .46 * Math.exp(-d / 10) + .13 * Math.exp(-d / 46) : .56 * Math.exp(-d / 9) + .16 * Math.exp(-d / 50);
    const swell = .045 * Math.exp(-Math.pow((d - (left ? 120 : 135)) / 60, 2));
    const fall = .03 * (x / 800) + .035 * (y / 560);
    const lum = 1 + swell - fall + .05 * (mott - .5) + .028 * fibre + .016 * grain;
    const rim = 1 - .16 * Math.exp(-de / .7);
    r = c[0] * lum * rim * (1 - .86 * fold); g = c[1] * lum * rim * (1 - 1.04 * fold); b = c[2] * lum * rim * (1 - 1.26 * fold); a = 1;
  }
  // The color of a half-covered pixel is stored at full strength.
  const un = a > 0 && a < 1 && dc > -.5 ? 1 / Math.max(a, .01) : 1;
  return [cl(r * un, 0, 255), cl(g * un, 0, 255), cl(b * un, 0, 255), cl(a) * 255];
}

// The slip: a piece cut from the same paper by hand, with a soft shadow.
function slip(x, y) {
  const torn = 1.5 * (fbm(x / 9, y / 9, 110, 3) - .5) + .7 * (vn(x / 1.3, y / 1.3, 115) - .5);
  const d = box(x, y, 12, 8, SLIP_W - 12, SLIP_H - 13, 2) + torn, sh = box(x, y - 4, 13, 9, SLIP_W - 13, SLIP_H - 13, 5);
  const shadow = .5 * step(-9, 5, sh), al = cl(d * 2 + .5);
  const cloud = fbm(x / 60 + 300, y / 60, 10, 5), mott = fbm(x / 17 + 300, y / 17, 20, 4);
  const fibre = vn(x * 1.1 + 14 * vn(y / 9, x / 40, 33), y * 2.6, 30) - .5;
  const age = Math.exp(-Math.max(d, 0) / 8) * (.08 + .75 * fbm(x / 22 + 300, y / 22, 60, 4));
  const brown = cl(age * .72 + .3 * (cloud - .5));
  // It was folded once, to the right of the words.
  const f = x - 281 - 1.2 * (fbm(y / 14, 5, 120, 2) - .5), crease = .09 * Math.exp(-Math.pow(f / .8, 2)) - .05 * Math.exp(-Math.pow((f - 1.8) / 1, 2));
  const lum = (1 + .05 * (mott - .5) + .03 * fibre - .05 * (y / SLIP_H) + (f > 0 ? -.018 : .012) - crease) * (1 - .2 * Math.exp(-Math.max(d, 0) / .7));
  const a = al + shadow * (1 - al), paper = a > 0 ? al / a : 0; // the rest of the color is the shadow's black
  return [[233, 172], [217, 132], [180, 80]].map(([light, dark]) => cl(mix(light, dark, brown) * lum * paper, 0, 255)).concat(a * 255);
}

// A white strip for rules and highlights: solid in the middle, gone at the ends.
const fade = (u) => [255, 255, 255, 255 * step(0, .2, u) * step(0, .2, 1 - u)];

// A thin white cross, for the close button.
const cross = (u, v) => {
  const x = (u - .5) * 32, y = (v - .5) * 32, along = Math.max(Math.abs(x), Math.abs(y));
  const off = Math.min(Math.abs(x - y), Math.abs(x + y)) / Math.SQRT2;
  return [255, 255, 255, 255 * cl(1.9 - off) * cl(10.5 - along)];
};

function draw(w, h, at) {
  const px = new Float32Array(w * h * 4);
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) px.set(at((i + .5) / w, (j + .5) / h), (j * w + i) * 4);
  return { w, h, px };
}

// Half the size, for when the game shows the texture smaller than it is.
function half({ w, h, px }) {
  const W = Math.max(1, w >> 1), H = Math.max(1, h >> 1), out = new Float32Array(W * H * 4);
  for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
    const sum = [0, 0, 0, 0], plain = [0, 0, 0];
    for (let n = 0; n < 4; n++) {
      const k = (Math.min(h - 1, j * 2 + (n >> 1)) * w + Math.min(w - 1, i * 2 + (n & 1))) * 4, al = px[k + 3];
      for (let c = 0; c < 3; c++) { sum[c] += px[k + c] * al; plain[c] += px[k + c]; }
      sum[3] += al;
    }
    const k = (j * W + i) * 4;
    for (let c = 0; c < 3; c++) out[k + c] = sum[3] > 0 ? sum[c] / sum[3] : plain[c] / 4;
    out[k + 3] = sum[3] / 4;
  }
  return { w: W, h: H, px: out };
}

// --- DXT5: each block of 4x4 pixels keeps two colors and two opacities, and
// where each pixel lies between them.
const to565 = (c) => (Math.round(cl(c[0], 0, 255) * 31 / 255) << 11) | (Math.round(cl(c[1], 0, 255) * 63 / 255) << 5) | Math.round(cl(c[2], 0, 255) * 31 / 255);
const from565 = (v) => [(v >> 11) * 255 / 31, ((v >> 5) & 63) * 255 / 63, (v & 31) * 255 / 31];
const palette = (c0, c1) => { const a = from565(c0), b = from565(c1), m = (t) => a.map((v, i) => v + (b[i] - v) * t); return [a, b, m(1 / 3), m(2 / 3)]; };
const opacities = (a0, a1) => a0 > a1 ? [a0, a1, ...[1, 2, 3, 4, 5, 6].map((k) => ((7 - k) * a0 + k * a1) / 7)] : [a0, a1, ...[1, 2, 3, 4].map((k) => ((5 - k) * a0 + k * a1) / 5), 0, 255];
const nearest = (list, far) => list.reduce((best, v, i) => far(v) < far(list[best]) ? i : best, 0);

function encodeBlock(block, out, o) {
  const al = block.map((p) => Math.round(p[3])), a0 = Math.max(...al), a1 = Math.min(...al), as = opacities(a0, a1);
  out[o] = a0; out[o + 1] = a1;
  let bits = 0n;
  al.forEach((v, i) => { bits |= BigInt(nearest(as, (x) => Math.abs(x - v))) << BigInt(3 * i); });
  for (let i = 0; i < 6; i++) out[o + 2 + i] = Number((bits >> BigInt(8 * i)) & 255n);
  // The line through the block's colors along which they differ most.
  const mean = [0, 1, 2].map((c) => block.reduce((t, p) => t + p[c], 0) / 16);
  let axis = [.6, .6, .5];
  for (let n = 0; n < 6; n++) {
    const next = [0, 0, 0];
    for (const p of block) { const t = (p[0] - mean[0]) * axis[0] + (p[1] - mean[1]) * axis[1] + (p[2] - mean[2]) * axis[2]; for (let c = 0; c < 3; c++) next[c] += t * (p[c] - mean[c]); }
    const l = Math.hypot(...next); if (l < 1e-6) break; axis = next.map((v) => v / l);
  }
  const ts = block.map((p) => (p[0] - mean[0]) * axis[0] + (p[1] - mean[1]) * axis[1] + (p[2] - mean[2]) * axis[2]);
  const at = (t) => mean.map((v, c) => v + axis[c] * t);
  let c0 = to565(at(Math.max(...ts))), c1 = to565(at(Math.min(...ts)));
  if (c0 < c1) [c0, c1] = [c1, c0];
  const colors = palette(c0, c1);
  let index = 0;
  block.forEach((p, i) => { index += nearest(colors, (q) => (q[0] - p[0]) ** 2 + (q[1] - p[1]) ** 2 + (q[2] - p[2]) ** 2) * 2 ** (2 * i); });
  out.writeUInt16LE(c0, o + 8); out.writeUInt16LE(c1, o + 10); out.writeUInt32LE(index, o + 12);
}

function dxt5({ w, h, px }) {
  const bw = Math.max(1, w >> 2), bh = Math.max(1, h >> 2), out = Buffer.alloc(bw * bh * 16);
  for (let j = 0; j < bh; j++) for (let i = 0; i < bw; i++) {
    const block = [];
    for (let n = 0; n < 16; n++) { const k = (Math.min(h - 1, j * 4 + (n >> 2)) * w + Math.min(w - 1, i * 4 + (n & 3))) * 4; block.push(px.subarray(k, k + 4)); }
    encodeBlock(block, out, (j * bw + i) * 16);
  }
  return out;
}

function unDxt5(data, w, h) {
  const px = new Uint8Array(w * h * 4), bw = w >> 2;
  for (let o = 0; o < data.length; o += 16) {
    const as = opacities(data[o], data[o + 1]), cs = palette(data.readUInt16LE(o + 8), data.readUInt16LE(o + 10)), ci = data.readUInt32LE(o + 12);
    let ai = 0n; for (let i = 0; i < 6; i++) ai |= BigInt(data[o + 2 + i]) << BigInt(8 * i);
    const bx = (o / 16 % bw) * 4, by = Math.floor(o / 16 / bw) * 4;
    for (let n = 0; n < 16; n++) { const c = cs[(ci >>> (2 * n)) & 3], k = ((by + (n >> 2)) * w + bx + (n & 3)) * 4; px.set([c[0], c[1], c[2], as[Number((ai >> BigInt(3 * n)) & 7n)]].map(Math.round), k); }
  }
  return px;
}

// --- BLP2, the game's texture file: a header, then the picture in ever
// smaller sizes.
function blp(picture) {
  const levels = [];
  for (let p = picture; ; p = half(p)) { levels.push(dxt5(p)); if (p.w === 1 && p.h === 1) break; }
  const header = Buffer.alloc(1172);
  header.write('BLP2'); header.writeUInt32LE(1, 4);
  header.set([2, 8, 7, 1], 8); // compressed, 8 bits of opacity, DXT5, with smaller sizes
  header.writeUInt32LE(picture.w, 12); header.writeUInt32LE(picture.h, 16);
  let offset = header.length;
  levels.forEach((data, i) => { header.writeUInt32LE(offset, 20 + 4 * i); header.writeUInt32LE(data.length, 84 + 4 * i); offset += data.length; });
  return { file: Buffer.concat([header, ...levels]), first: levels[0] };
}

function png(w, h, px) {
  const table = Array.from({ length: 256 }, (_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
  const crc = (b) => { let c = ~0; for (const x of b) c = table[(c ^ x) & 255] ^ (c >>> 8); return (~c) >>> 0; };
  const chunk = (type, data) => { const o = Buffer.alloc(12 + data.length); o.writeUInt32BE(data.length); o.write(type, 4); data.copy(o, 8); o.writeUInt32BE(crc(o.subarray(4, 8 + data.length)), 8 + data.length); return o; };
  const head = Buffer.alloc(13); head.writeUInt32BE(w); head.writeUInt32BE(h, 4); head.set([8, 6], 8);
  const raw = Buffer.alloc(h * (w * 4 + 1)); for (let j = 0; j < h; j++) raw.set(px.subarray(j * w * 4, (j + 1) * w * 4), j * (w * 4 + 1) + 1);
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}

const dir = path.join(__dirname, '..', 'Textures');
fs.mkdirSync(dir, { recursive: true });
const halves = ['BookLeft', 'BookRight'].map((name, side) => {
  const { file, first } = blp(draw(TEX, TEX, (u, v) => book((side + u) * BOOK_W / 2, v * BOOK_H)));
  fs.writeFileSync(path.join(dir, name + '.blp'), file);
  return unDxt5(first, TEX, TEX);
});
const note = blp(draw(512, 128, (u, v) => slip(u * SLIP_W, v * SLIP_H)));
fs.writeFileSync(path.join(dir, 'Slip.blp'), note.file);
fs.writeFileSync(path.join(dir, 'Fade.blp'), blp(draw(256, 8, fade)).file);
fs.writeFileSync(path.join(dir, 'Close.blp'), blp(draw(32, 32, cross)).file);
if (process.argv[2]) {
  const px = new Uint8Array(TEX * TEX * 8);
  for (let j = 0; j < TEX; j++) halves.forEach((p, side) => px.set(p.subarray(j * TEX * 4, (j + 1) * TEX * 4), (j * 2 + side) * TEX * 4));
  fs.writeFileSync(process.argv[2], png(TEX * 2, TEX, px));
  if (process.argv[3]) fs.writeFileSync(process.argv[3], png(512, 128, unDxt5(note.first, 512, 128)));
}
