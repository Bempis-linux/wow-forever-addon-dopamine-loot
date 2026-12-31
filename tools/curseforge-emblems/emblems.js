// Feature emblems for the CurseForge page, in the manner of the popup emblems (1.7.0/emblems/src/emblems.js):
// a 32 x 32 sheet, two or three flat tones, no thin lines. A dark keyline makes them read on a light page too.
const N = v => +v.toFixed(2), INK = '#0c0a10';
const G = { d: '#94692a', m: '#e6b24c', l: '#ffeab0' }, P = { d: '#6a2bb8', m: '#b367ff', l: '#f0dcff' }, O = { d: '#b8420a', m: '#ff8f1f', l: '#ffe9a6' },
  L = { d: '#12752a', m: '#35c64a', l: '#c8f7b4' }, S = { d: '#6f6880', m: '#a9a2b8', l: '#ebe7f2' }, B = { d: '#5f351b', m: '#93592f', l: '#c98a52' };
const p = (d, f, x = '') => `<path d="${d}" fill="${f}" ${x}/>`;
const ln = (d, c, w = 2) => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const o = (x, y, r, f) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${f}"/>`;
const el = (x, y, a, b, f, e = '') => `<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${f}" ${e}/>`;
const turn = (s, a, x = 16, y = 16) => `<g transform="rotate(${a} ${x} ${y})">${s}</g>`;
const glint = (x, y, R, f, k = .2) => { const c = R * k; return p(`M${x} ${y - R}Q${x + c} ${y - c} ${x + R} ${y}Q${x + c} ${y + c} ${x} ${y + R}Q${x - c} ${y + c} ${x - R} ${y}Q${x - c} ${y - c} ${x} ${y - R}Z`, f); };
const coin = (x, y, r, a = 0) => turn(el(x, y, r, r * .86, G.d) + el(x - .3, y - .5, r * .84, r * .7, G.m) + el(x - .3, y - .5, r * .42, r * .34, G.l), a, x, y);
const EMBLEMS = {
  // a sword landing point down in its ring of light
  popups: () => el(16, 26, 13, 4.600, 'none', `stroke="${O.m}" stroke-width="2.400"`) + el(16, 26, 6.500, 2.200, O.l)
    + p('M13.400 9H16V27L13.400 22.500Z', S.l) + p('M16 9H18.600V22.500L16 27Z', S.m)
    + p('M9 7.500C11 8.300 21 8.300 23 7.500L23.500 10.500C21 11.300 11 11.300 8.500 10.500Z', G.m) + p('M14.500 3H17.500V8H14.500Z', B.m) + o(16, 2.700, 2.100, O.m)
    + glint(5.500, 17, 4.600, O.l, .24) + glint(26.800, 15.300, 3.700, O.l, .24),
  // a gem and coins thrown up out of the ground
  rain: () => p('M12.500 .800H20.500L24.500 5.600L16.500 15L8.500 5.600Z', P.m) + p('M12.500 .800H20.500L24.500 5.600H8.500Z', P.l) + p('M16.500 5.600H24.500L16.500 15Z', P.d)
    + coin(5.400, 17, 4.700, -28) + coin(26.300, 13.500, 4.700, 24) + coin(18, 21, 3.900, 8)
    + p('M1 31.500L4 27.300L8.500 28.600L12 26L16.500 28.300L21 26.300L24.500 28.500L28.500 27.300L31 31.500Z', B.m) + p('M8 31.500L12 29L16.500 30.200L21 29.200L24.500 31.500Z', G.l),
  // a herb pulled up, roots and all
  gathering: () => ln('M16 23C14 26 11 26 9 30M16 23C16 26 17 28 16 31M16 23C18 26 21 26 23.500 29.500', B.l, 2.200) + ln('M16 24V11', L.d, 2.800)
    + p('M15.500 22.500C8 24 2.500 20 1.500 12.500C9 12 15 15.500 15.500 22.500Z', L.m) + p('M15.500 22.500C8 24 2.500 20 1.500 12.500C5 16.500 9.500 20 15.500 22.500Z', L.d)
    + p('M16.500 22.500C24 24 29.500 20 30.500 12.500C23 12 17 15.500 16.500 22.500Z', L.m) + p('M16.500 22.500C17 15.500 23 12 30.500 12.500C26 15 21 18 16.500 22.500Z', L.l)
    + [0, 72, 144, 216, 288].map(a => turn(el(16, 3.700, 2.900, 3.500, P.m), a, 16, 7.500)).join('') + o(16, 7.500, 2.600, G.l),
  // a hammer inside the crafting ring, struck and sparking
  crafting: () => ln('M23.500 4.200A14 14 0 1 0 29.800 14', O.m, 2.600) + glint(27, 6.300, 5.300, O.l, .22)
    + turn(p('M14.500 13H17.500V27.500H14.500Z', B.l) + p('M16 13H17.500V27.500H16Z', B.m) + p('M8.500 7H20.500L24 9V12.500L20.500 14.500H8.500Z', S.m) + p('M8.500 7H20.500L24 9V10H8.500Z', S.l) + p('M8.500 7H11V14.500H8.500Z', S.d), 38),
  // the XP bar with two strokes up
  leveling: () => p('M16 .500L26.500 9.500V14.500L16 5.700L5.500 14.500V9.500Z', G.m) + p('M16 .500L26.500 9.500V11.300L16 2.500L5.500 11.300V9.500Z', G.l)
    + p('M16 9.800L26.500 18.800V22.300L16 13.800L5.500 22.300V18.800Z', G.d)
    + `<rect x=".800" y="24.800" width="30.400" height="6.400" rx="2.200" fill="#3d1a70"/><path d="M3 24.800H20.500V31.200H3A2.200 2.200 0 0 1 .800 29V27A2.200 2.200 0 0 1 3 24.800Z" fill="${P.m}"/><rect x="2.800" y="26" width="16" height="1.800" rx=".900" fill="${P.l}"/>` + glint(21, 28, 5.200, G.l, .24),
  // a backpack stuffed until the padlock holds it
  bags: () => ln('M12.500 5C12.500 .600 19.500 .600 19.500 5', B.d, 2.400)
    + p('M6 17C2 17 .500 20 .800 24.500C1 28.500 3.500 30 7 29.500ZM26 17C30 17 31.500 20 31.200 24.500C31 28.500 28.500 30 25 29.500Z', B.d)
    + p('M8 6C11 3.500 21 3.500 24 6C27.500 11 29 20 27.500 27C26.800 31.700 5.200 31.700 4.500 27C3 20 4.500 11 8 6Z', B.m) + p('M24 6C27.500 11 29 20 27.500 27C27 30 22 30.700 17.500 30.700C24 27 25 15 24 6Z', B.d)
    + p('M8 6C11 3.500 21 3.500 24 6C26 9 27 12 27.200 15.300C21 18.500 11 18.500 4.800 15.300C5 12 6 9 8 6Z', B.l)
    + p('M8.800 5.500L11.500 4.600V17.300L8.200 16.700ZM23.200 5.500L20.500 4.600V17.300L23.800 16.700Z', B.d)
    + ln('M12.900 19V16A3.100 3.100 0 0 1 19.100 16V19', S.l, 2.200) + `<rect x="10" y="18" width="12" height="9.500" rx="2" fill="${G.m}"/><rect x="10" y="18" width="12" height="3" rx="1.500" fill="${G.l}"/>` + o(16, 22.700, 1.500, INK) + p('M15.200 23H16.800V25.800H15.200Z', INK),
};
const svg = (id, s) => `<svg xmlns="http://www.w3.org/2000/svg" width="${s}" height="${s}" viewBox="-1.500 -1.500 35 35"><defs><filter id="k${id}" x="-20%" y="-20%" width="140%" height="140%"><feMorphology in="SourceAlpha" operator="dilate" radius="1.100" result="d"/><feFlood flood-color="${INK}"/><feComposite in2="d" operator="in" result="e"/><feMerge><feMergeNode in="e"/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs><g filter="url(#k${id})">${EMBLEMS[id]()}</g></svg>`;
module.exports = { EMBLEMS, svg };
