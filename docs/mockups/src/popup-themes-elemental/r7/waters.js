// ---------- the three waters: [how it is lit, the shader, its values] ----------
const WATERS = {
  rings: ['light', SHADERS.rings.replace("m = .16 + 1.7 * ss(.34, .70,", "m = .03 + 2.9 * ss(.44, .76,").replace("1.25 * exp(-q * q * 1.6) + .16 * tail + .34 * fine", "2.0 * exp(-q * q * 2.2) + .10 * tail + .42 * fine"), ['cx', 'cy', 'ky', 'Rp', 't', 'rg[21]', 'bk', 'lt', 'al']],
  ring2: ['heat', SHADERS.coil.replace('float heat(vec2 p) {', 'float coil1(vec2 p, float side) {') + '\nfloat heat(vec2 p) { return p.y > oy + hh ? coil1(vec2(p.x, p.y - hh), 1.) : coil1(p, -1.); }',
    ['cx', 'cy', 'fl', 'kf', 't', 'fs', 'er', 'ht', 'rg', 'tn', 'tl0', 'tl1', 'q0', 'q1', 'fo', 'ph', 'Rt', 'H', 'n', 'w', 'oy', 'hh']],
  // the splash: water made of light. One smooth body (fingers that run into each other the way drops do), but you see it by the light bent in it: many strands, hair-fine to thick, that
  // follow its curves round every tip, brighter where the surface turns to the light, broken and uneven everywhere, with a few rounded holes opening as it thins. The pattern is tied to
  // the water (hn: how far it is stretched), so it shoots up with it and comes down with it. ly 0: the far side, behind the item. ly 1: the near side
  splash: ['light', `float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
float strand(float x, float seed, float w) { float i = floor(x + .5), e = max(fwidth(x), 1e-4), r = nz(i * .137 + seed, .31 + i * .211), wd = w * (.55 + 1.5 * r * r); return exp(-sq((x - i) / (e * wd))) * ss(.30, .75, r) * min(1., .55 / (e * wd)); }
float lum(vec2 p) { float h = cy - p.y, X = p.x - cx, Y = h / hn, up = ss(6., 70., h); X -= (nl(h * .0021 - t * .30, .37 + ly * .4) - .5) * 14. * up;
  float el = length(vec2(X / fw, h / fh)), d = (el - 1.) / max(length(vec2(X / (fw * fw), h / (fh * fh))) / max(el, .001), .001);
  for (int i = 0; i < 4; i++) { float H = fg[i * 5 + 2]; if (H < 3.) continue; float r1 = fg[i * 5 + 3], r2 = fg[i * 5 + 4], y = clamp(h / H, 0., 1.2), x = X - fg[i * 5] - fg[i * 5 + 1] * y * y, L = max(H - r2, abs(r1 - r2) + 1.), b = (r1 - r2) / L, a = sqrt(1. - b * b), fi = float(i); vec2 q = vec2(abs(x), h); float k = dot(q, vec2(-b, a)), di = k < 0. ? length(q) - r1 : k > a * L ? length(q - vec2(0., L)) - r2 : dot(q, vec2(a, b)) - r1;
    di -= (1.7 * sin(h * .080 - t * 8. + fi * 2.1) + 1.2 * sin(h * .043 - t * 5. + fi)) * ss(18., 80., h); d = smin(d, di, 20.); }
  // the jets: thin runs of water on their own curves. Each swells and narrows unevenly along its length, more and more (bz), until it comes apart into beads; it goes dark from its tip down (ct)
  float jd = 99., jb = 0.; for (int i = 0; i < 10; i++) { float H = jt[i * 5 + 2]; if (H < 4.) continue; float fi = float(i), le = jt[i * 5 + 1], y = clamp(h / H, 0., 1.); vec2 q = vec2(X - jt[i * 5], h);
    for (int k = 0; k < 3; k++) { vec2 T = vec2(2. * le * y, H); y = clamp(y + dot(q - vec2(le * y * y, H * y), T) / dot(T, T), 0., 1.); }   // the nearest point on its curve
    float s = H * y, wv = sin(s * (.17 + .05 * fract(fi * .618)) + fi * 2.3 + 5. * nl(s * .009 + fi * .17, fi * .29)) * .75 + sin(s * .083 + fi * 1.7) * .4, r = mix(jt[i * 5 + 3], jt[i * 5 + 4], pow(y, .42)), rr = r * (1. + bz * ss(.12, .75, y) * (wv - .30 * bz)) + jt[i * 5 + 4] * .75 * exp(-sq((y - .965) * H / (3.5 + jt[i * 5 + 4]))), di = max(length(q - vec2(le * y * y, s)) - rr, -h - 2.), yc = y;
    float br = 1. - ss(ct - .22, ct + .10, yc + .13 * sin(fi * 4.1)); if (di < jd) { jd = di; jb = br * (.55 + .45 * fract(fi * .381 + .3)); } d = smin(d, di + 34. * (1. - ss(0., .5, br)), 16. * (1. - yc) * (1. - yc) + .5); }
  if (d > 30.) return 0.; float n = nl(X * .0070 + ly * .43 + .1, Y * .0036 - fl), n1 = nl(X * .0120 + .6, Y * .0060 - fl * 1.2 + ly * .3); d += (n1 - .5) * 9. * up;
  vec2 g = vec2(dFdx(d), dFdy(d)); g /= max(length(g), 1e-4); float turn = dot(g, vec2(-.62, .78)), side = .18 + 1.1 * ss(-.4, .95, turn), vary = ss(.30, .72, nl(X * .0085 + h * .003 + .2, Y * .0062 - fl * 1.4 + ly * .2)), in1 = max(-d, 0.), body = ss(1.5 + sf * .7, -3. - sf, d);
  // rounded holes, only where the water has stretched thin
  float ho = nl(X * .0150 + .35 + ly * .5, Y * .0085 - fl * 1.1 + .7) - th0 * ss(20., 90., h), open = ss(-.01, .05, ho), rimh = exp(-sq(ho / max(fwidth(ho) * 1.6 * k1, 1e-4))) * ss(20., 60., h) * step(.02, th0);
  // strands: they run along the body's own curves, fine ones between thick ones
  float c = d * .085 + (n - .5) * mix(2.2, 3.4, fine), s1 = strand(c, .1, 1.5 * k1), s2 = strand(c * 2.3 + (n1 - .5) * 1.6 + .4, .53, .9 * k1), far = exp(-in1 / 26.);
  float edge = exp(-sq((d + 1.4) / (1.0 + .9 * ss(0., 1., turn)))) * side * (.12 + 1.5 * vary);
  float v = body * open * (s1 * (.25 + 1.7 * vary) * (.5 + side) * (.35 + .65 * far) + s2 * .75 * fine * (.2 + 1.2 * vary) + exp(-in1 / 6.) * .30 * side + .085 + .22 * pow(1. - abs(n * 2. - 1.), 5.)) + edge * open * ln * (1. - min(1., sf / 9.)) + rimh * body * .8 * vary;
  v *= 1. + 1.6 * lt; v += body * (lt * 1.9 * exp(-max(h, 0.) / 52.) + hc * exp(-max(h, 0.) / 30.));
  v = v * al * ss(26., -2., jd - 26. * (1. - ss(30., 95., h)) - 8.); v += (ss(.9, -.9, jd) * (.75 + .9 * vary) + exp(-max(jd, 0.) / 3.6) * .20 + ss(0., -2.6, jd) * 1.1) * jb * ja; return v * ss(-fh, fh * 1.6, h); }`, ['cx', 'cy', 't', 'bz', 'ct', 'ja', 'jt[50]', 'fw', 'fh', 'hn', 'fl', 'th0', 'k1', 'lt', 'hc', 'ln', 'sf', 'fine', 'al', 'ly', 'fg[20]']],
  // the last version's ripples and splash, for comparing
  rings6: ['light6', SHADERS.rings, ['cx', 'cy', 'ky', 'Rp', 't', 'rg[21]', 'bk', 'lt', 'al']],
  splash6: ['water6', `float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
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
