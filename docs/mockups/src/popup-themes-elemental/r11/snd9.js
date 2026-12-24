// ---------- sound: three soft ticks climbing, each with a low pull under it, a held breath, the hit ----------
defSound('E2', 3, () => { const k = pick([1, 1, 1.1225, .8909]); tone(1318 * k, .2, .016, 'sine', .04, .5, .08); bell(523 * k, .5, .05, .24); tone(98, .3, .12, 'sine', .24, .6);
  [[659, .79], [784, 1.0], [1046, 1.17]].forEach(([f, at], i) => { tone(140 * k, .15, .05 + i * .02, 'sine', at - .13, 2.1 + i * .3, .11); bell(f * k, .3, .045 + i * .012, at); tone(f * k * 2, .05, .02 + i * .006, 'sine', at, 1, .004); tone(150 + 30 * i, .1, .1 + i * .03, 'sine', at, .6); });
  tone(262 * k, .2, .03, 'triangle', 1.2, 1.5, .1); tone(277 * k, .18, .02, 'triangle', 1.22, 1.5, .1);   // it strains, a little out of tune with itself
  const hit = 1.56; tone(160, .08, .2, 'sine', hit, .4); tone(82, 1.2, .48, 'sine', hit, .5); tone(41, 1.6, .34, 'sine', hit); [1, 1.5, 2, 3].forEach((m, i) => bell(523 * k * m, 1.4, .036 - i * .007, hit + .03 + i * .05)); });
