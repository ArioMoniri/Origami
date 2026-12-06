const { chromium } = require('playwright');
const fs = require('fs');
function squircle(cx, cy, r, n = 5, steps = 256) {
  let d = '';
  for (let i = 0; i <= steps; i++) {
    const t = (i / steps) * 2 * Math.PI;
    const c = Math.cos(t), s = Math.sin(t);
    const x = cx + r * Math.sign(c) * Math.pow(Math.abs(c), 2 / n);
    const y = cy + r * Math.sign(s) * Math.pow(Math.abs(s), 2 / n);
    d += (i ? 'L' : 'M') + x.toFixed(2) + ' ' + y.toFixed(2);
  }
  return d + 'Z';
}
const FOX = "M16.7410714,20.2105263 L30.1339286,20.2105263 L36.8303571,3.36842105 L43.5267857,0 L46.875,6.73684211 L43.5267857,23.5789474 L46.875,43.7894737 L46.875,53.8947368 L23.4375,64 L0,53.8947368 L0,43.7894737 L3.34821429,23.5789474 L0,6.73684211 L3.34821429,0 L10.0446429,3.36842105 L16.7410714,20.2105263 Z M20.0892857,41.6842105 L20.7589286,44.2105263 L23.4375,45.4736842 L26.1160714,44.2105263 L26.7857143,41.6842105 L23.4375,40.4210526 L20.0892857,41.6842105 Z M36.8303571,42.1052632 L26.7857143,47.5789474 L20.0892857,47.5789474 L10.0446429,42.1052632 L20.0892857,53.0526316 L18.4151786,60.6315789 L23.4375,64 L28.4598214,60.6315789 L26.7857143,53.0526316 L36.8303571,42.1052632 Z";
const sq = squircle(512, 512, 412);
// fox: 46.875 x 64 units, scaled to ~520 tall, centred slightly low
const s = 8.2, fw = 46.875 * s, fh = 64 * s, fx = 512 - fw / 2, fy = 512 - fh / 2 + 6;
const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
  <linearGradient id="paper" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FBF7EF"/><stop offset="1" stop-color="#E8DFCE"/></linearGradient>
  <linearGradient id="ink" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#2B2A28"/><stop offset="1" stop-color="#121211"/></linearGradient>
  <clipPath id="clip"><path d="${sq}"/></clipPath>
  <clipPath id="foxclip"><path transform="translate(${fx} ${fy}) scale(${s})" fill-rule="evenodd" d="${FOX}"/></clipPath>
  <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="10" stdDeviation="12" flood-color="#000" flood-opacity="0.28"/></filter>
  <filter id="foxshadow" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="6" stdDeviation="8" flood-color="#3a2a10" flood-opacity="0.22"/></filter>
</defs>
<g filter="url(#shadow)"><path d="${sq}" fill="url(#paper)"/></g>
<g clip-path="url(#clip)">
  <!-- creases: a sheet that has been folded and opened again -->
  <path d="M100 100 L924 924 M924 100 L100 924" stroke="#CFC4AE" stroke-width="2.5" opacity="0.55"/>
  <path d="M512 100 V924 M100 512 H924" stroke="#CFC4AE" stroke-width="2.5" opacity="0.4"/>
  <path d="M100 100 L512 512 L100 924 Z" fill="#fff" opacity="0.22"/>
  <path d="M924 100 L512 512 L924 924 Z" fill="#8a7a5c" opacity="0.07"/>
  <path d="${sq}" fill="none" stroke="#fff" stroke-width="6" opacity="0.6"/>
</g>
<g filter="url(#foxshadow)"><path transform="translate(${fx} ${fy}) scale(${s})" fill="url(#ink)" fill-rule="evenodd" d="${FOX}"/></g>
<g clip-path="url(#foxclip)">
  <!-- one lit facet, as if the right half were folded toward the light -->
  <rect x="512" y="0" width="512" height="1024" fill="#fff" opacity="0.07"/>
  <path d="M${fx} ${fy} L512 ${fy + fh * 0.33} L${fx + fw} ${fy} L${fx + fw} ${fy + 60} L512 ${fy + fh * 0.33 + 40} L${fx} ${fy + 60}Z" fill="#fff" opacity="0.05"/>
</g>
</svg>`;
fs.writeFileSync('icon.svg', svg);
// menu bar template: plain mark, black on transparent
const mark = (px) => `<svg xmlns="http://www.w3.org/2000/svg" width="${px}" height="${px}" viewBox="-10.5 -1 68 66"><path fill="#000" fill-rule="evenodd" d="${FOX}"/></svg>`;
(async () => {
  const b = await chromium.launch();
  const shot = async (html, size, out) => {
    const p = await b.newPage({ viewport: { width: size, height: size }, deviceScaleFactor: 1 });
    await p.setContent(`<body style="margin:0;background:transparent">${html}</body>`);
    await p.screenshot({ path: out, omitBackground: true });
    await p.close();
  };
  await shot(svg, 1024, 'icon-1024.png');
  for (const px of [18, 36, 54]) await shot(mark(px), px, `status-${px}.png`);
  await b.close();
})();
