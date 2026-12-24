// ---------- sounds: soft, tonal, a different note now and then so they wear well ----------
const ROOT = () => pick([1, 1, 1.1225, .8909]);
defSound('BK', 3, () => { const k = ROOT(); tone(82 * k, .95, .16, 'sine', .06, 1.9, .55); tone(164 * k, .8, .05, 'sine', .2, 1.9, .5); tone(523 * k, .34, .018, 'sine', .62, 1.25, .2);   // it swells as it comes, then a breath while it hangs
  const hit = 1.09; tone(150, .08, .2, 'sine', hit, .4); tone(74, 1.2, .5, 'sine', hit, .5); tone(41, 1.7, .36, 'sine', hit); noise(.5, .05, 620, .5, hit, 'lowpass'); [1, 1.5, 2].forEach((m, i) => bell(392 * k * m, 1.3, .036 - i * .009, hit + .04 + i * .06)); });
defSound('EC', 3, () => { const k = ROOT(); tone(1318 * k, .22, .016, 'sine', .06, .5, .08); bell(523 * k, .5, .05, .28); tone(98, .3, .12, 'sine', .28, .6);
  [[659, .875], [784, 1.045], [1046, 1.175]].forEach(([f, at], i) => { bell(f * k, .3, .045 + i * .012, at); tone(f * k * 2, .05, .02 + i * .006, 'sine', at); tone(150 + 30 * i, .09, .1, 'sine', at, .6); });   // tick, tick, tick
  const hit = 1.32; tone(160, .08, .2, 'sine', hit, .4); tone(82, 1.2, .48, 'sine', hit, .5); tone(41, 1.6, .32, 'sine', hit); [1, 1.5, 2, 3].forEach((m, i) => bell(523 * k * m, 1.4, .036 - i * .007, hit + .03 + i * .05)); });
defSound('FR', 3, () => { const k = ROOT(); for (let i = 0; i < 15; i++) { const at = .08 + .5 * Math.pow(Math.random(), .8); tone(pick(SCALE) * k * pick([1, 2]), .06, rnd(.007, .02), 'sine', Math.min(.55, at), .8, .003); }   // a light patter, cut off when it stops; then nothing at all
  tone(196 * k, .22, .07, 'sine', .96, 3, .15); tone(392 * k, .2, .03, 'sine', .98, 3, .15);
  const hit = 1.24; tone(160, .08, .2, 'sine', hit, .4); tone(78, 1.2, .5, 'sine', hit, .5); tone(39, 1.7, .36, 'sine', hit); [1.5, 1, 2, 2.5].forEach((m, i) => bell(523 * k * m, 1.3, .034 - i * .006, hit + .03 + [0, .05, .09, .17][i])); });
