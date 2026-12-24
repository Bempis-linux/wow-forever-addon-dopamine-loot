// ---------- the three waters: [how it is lit, the shader, its values] ----------
const WATERS = {
  rings: ['light', SHADERS.rings, ['cx', 'cy', 'ky', 'Rp', 't', 'rg[21]', 'bk', 'lt', 'al']],
  ring2: ['heat', SHADERS.coil.replace('float heat(vec2 p) {', 'float coil1(vec2 p, float side) {') + '\nfloat heat(vec2 p) { return p.y > oy + hh ? coil1(vec2(p.x, p.y - hh), 1.) : coil1(p, -1.); }',
    ['cx', 'cy', 'fl', 'kf', 't', 'fs', 'er', 'ht', 'rg', 'tn', 'tl0', 'tl1', 'q0', 'q1', 'fo', 'ph', 'Rt', 'H', 'n', 'w', 'oy', 'hh']],
  // the splash: one body of water. Up to five fingers of it on a spreading foot, uneven, with rounded ends, and up to four beads. They all run into each other the way drops do: the water
  // hangs in a web between two fingers, and a bead draws out a neck before it lets go. Bright at its edges, dark and see-through inside. ly 0: the far side, behind the item. ly 1: the low near side
  splash: ['water', `float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
vec2 water(vec2 p) { float h = cy - p.y, X = p.x - cx, up = ss(8., 70., h); X -= (nl(h * .0021 - t * .34, .37 + ly * .4) - .5) * 13. * up * wb;
  float el = length(vec2(X / fw, h / fh)), near = 99., d = (el - 1.) / max(length(vec2(X / (fw * fw), h / (fh * fh))) / max(el, .001), .001), ax = 0.;
  for (int i = 0; i < 5; i++) { float H = fg[i * 5 + 2]; if (H < 3.) continue; float r1 = fg[i * 5 + 3], r2 = fg[i * 5 + 4], y = clamp(h / H, 0., 1.2), x = X - fg[i * 5] - fg[i * 5 + 1] * y * y, L = max(H - r2, abs(r1 - r2) + 1.), b = (r1 - r2) / L, a = sqrt(1. - b * b); vec2 q = vec2(abs(x), h); float k = dot(q, vec2(-b, a)), fi = float(i), di = k < 0. ? length(q) - r1 : k > a * L ? length(q - vec2(0., L)) - r2 : dot(q, vec2(a, b)) - r1;
    di -= wb * (1.5 * sin(h * .088 - t * 8. + fi * 2.1) + 1.0 * sin(h * .047 - t * 5. + fi)) * ss(18., 70., h); d = smin(d, di, 24.); }
  for (int i = 0; i < 4; i++) if (bd[i * 3 + 2] > .3) { float b = length(vec2(p.x - cx - bd[i * 3], (h - bd[i * 3 + 1]) * .78)) - bd[i * 3 + 2]; near = min(near, b); d = smin(d, b, 11.); }
  float spot = 0.; for (int i = 0; i < 4; i++) { float r = bd[i * 3 + 2]; if (r > .3) spot += exp(-sq(length(vec2(p.x - cx - bd[i * 3] + r * .25, h - bd[i * 3 + 1] - r * .3)) / (r * .45))); }
  if (d > 36.) return vec2(0.); float in1 = -min(d, 0.), low = ss(-fh * .9, fh * .7, h), up1 = mix(ss(fh * .3, fh * 2.6, h), 1., ly), bead = ss(3., -1., near);
  // lit from the upper left: thick and near white where the water turns that way, almost gone on the other side
  vec2 g = vec2(dFdx(d), dFdy(d)); g /= max(length(g), 1e-4); float turn = dot(g, vec2(-.62, .78)), m = (.10 + 1.55 * ss(-.35, .95, turn)) * (.45 + 1.0 * ss(.28, .74, nl(X * .006 + h * .0032 - t * .40, .5 + ly * .2))) * mix(1., .55, bead), wd = mix(.75, 1.9, ss(0., 1., turn));
  float v = exp(-sq((d + .8 * wd) / wd)) * (.72 + 1.7 * lt) * m * ln * up1 + step(d, 0.) * exp(-in1 / 5.6) * (.40 + .7 * lt) * (m + .12) * up1 + .07 * (1. + 5. * lt) * exp(-max(d, 0.) / 8.) * step(0., d) * up1;
  // inside: broad, soft lights that follow the bend of the water as they slide up it, and the glow of the hit held low in it
  float bx = X * .0066 - in1 * .0062 + (nl(h * .0046 - t * .5, .2) - .5) * .24, c1 = 1. - abs(nl(bx + .2 + ly * .3, h * .0021 - t * .46) * 2. - 1.), c2 = ss(.52, .82, nl(bx * 1.6 + .6, h * .0026 - t * .66)), deep = ss(1., 9., in1);
  v += deep * (.60 * pow(c1, 6.) + .20 * c2 + .045 + (.08 + .95 * lt) * exp(-max(h, 0.) / 58.) + hc * exp(-max(h, 0.) / 40.));
  v = v * low + spot * .9; float keep = mix(al, bl, bead); return vec2(v, dk * ss(1., -4., d) * low) * keep; }`, ['cx', 'cy', 't', 'fw', 'fh', 'wb', 'lt', 'dk', 'al', 'ly', 'bl', 'ln', 'hc', 'fg[25]', 'bd[12]']]
};
