// Renders the SVG icons to PNG, plus the logo, button frames and a game-screen mockup.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const [, , svgDir, outDir, fontFile] = process.argv;
fs.mkdirSync(outDir, { recursive: true });
const font = fs.readFileSync(fontFile).toString('base64');
const FONT_CSS = `@font-face{font-family:Fredoka;font-weight:700;src:url(data:font/woff2;base64,${font}) format('woff2');}
html,body{margin:0;background:transparent;font-family:Fredoka;}`;
const O = '#2a2340';

// glossy 9-slice frames (rounded, thick outline, light top)
function frame(w, h, top, bottom, r, stroke = O) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">
  <defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${top}"/><stop offset="1" stop-color="${bottom}"/></linearGradient></defs>
  <rect x="5" y="5" width="${w - 10}" height="${h - 10}" rx="${r}" fill="url(#g)" stroke="${stroke}" stroke-width="8"/>
  <rect x="16" y="13" width="${w - 32}" height="${(h - 26) * 0.42}" rx="${r * 0.7}" fill="#fff" opacity="0.32"/>
  </svg>`;
}

const LOGO = `<svg xmlns="http://www.w3.org/2000/svg" width="1400" height="560" viewBox="0 0 1400 560">
<defs>
 <linearGradient id="t1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#bfe6ff"/></linearGradient>
 <linearGradient id="t2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff27a"/><stop offset="1" stop-color="#ffa600"/></linearGradient>
 <linearGradient id="rib" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5fb4ff"/><stop offset="1" stop-color="#1f5fd0"/></linearGradient>
</defs>
<path d="M170 330 L1230 330 L1290 420 L1230 510 L170 510 L110 420 Z" fill="url(#rib)" stroke="${O}" stroke-width="16" stroke-linejoin="round"/>
<text x="700" y="250" text-anchor="middle" font-family="Fredoka" font-weight="700" font-size="132" fill="url(#t1)" stroke="${O}" stroke-width="30" paint-order="stroke" stroke-linejoin="round" transform="rotate(-3 700 200)">ROLL A TOILET PAPER</text>
<text x="700" y="468" text-anchor="middle" font-family="Fredoka" font-weight="700" font-size="128" fill="url(#t2)" stroke="${O}" stroke-width="28" paint-order="stroke" stroke-linejoin="round">FOR AN EGG!</text>
</svg>`;

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ deviceScaleFactor: 1 });
  const shot = async (svgText, file) => {
    await page.setContent(`<style>${FONT_CSS}</style>${svgText}`);
    await page.evaluate(() => document.fonts.ready);
    const el = await page.$('svg');
    await el.screenshot({ path: path.join(outDir, file), omitBackground: true });
  };
  const icons = fs.readdirSync(svgDir).filter(f => f.endsWith('.svg')).map(f => f.replace('.svg', ''));
  for (const name of icons) await shot(fs.readFileSync(path.join(svgDir, name + '.svg'), 'utf8'), `Icon_${name}.png`);
  // ===== the mockup: the new compact tile layout =====
  const img = f => `data:image/png;base64,${fs.readFileSync(path.join(outDir, f)).toString('base64')}`;
  const tiles = [['Pets','Pets','#ffb928'],['Eggs','Eggs','#aa5af0'],['Upgrades','Upgrades','#3cc85a'],['Paper','Paper','#3c96ff'],
    ['Rebirth','Rebirth','#f05078'],['Worlds','Worlds','#28bec8'],['Rewards','Rewards','#ff823c'],['Achievements','Goals','#7864ff'],
    ['Index','Index','#e6aa1e'],['Auto','Auto','#6e788c']];
  const tile = (icon, text, color, extra='') => `<div class="tile" style="background:linear-gradient(${color},${color}cc)">
     <img src="${img('Icon_' + icon + '.png')}"><span>${text}</span>${extra}</div>`;
  const html = `<style>${FONT_CSS}
  body{width:1280px;height:720px;position:relative;overflow:hidden;
    background:linear-gradient(#7fd0ff 0%,#bfe9ff 38%,#8fdc6a 38.2%,#5fbf45 100%);}
  .checker{position:absolute;left:0;right:0;top:274px;bottom:0;
    background:conic-gradient(#78cf55 25%,#62bb45 0 50%,#78cf55 0 75%,#62bb45 0) 0 0/120px 60px;
    transform:perspective(500px) rotateX(55deg);transform-origin:top;opacity:.95}
  .txt{position:absolute;color:#fff;-webkit-text-stroke:5px ${O};paint-order:stroke fill}
  .grid{position:absolute;left:16px;top:112px;display:grid;grid-template-columns:62px 62px;gap:6px}
  .tile{position:relative;width:62px;height:62px;border-radius:12px;border:3px solid ${O};box-sizing:border-box;overflow:hidden;
     box-shadow:inset 0 14px 0 rgba(255,255,255,.25)}
  .tile img{position:absolute;left:8px;top:1px;width:42px;height:42px;object-fit:contain}
  .tile span{position:absolute;left:0;right:0;bottom:1px;text-align:center;color:#fff;font-size:13px;-webkit-text-stroke:3px ${O};paint-order:stroke fill}
  .shop{position:absolute;left:16px;top:64px;width:130px;height:42px;border-radius:12px;border:3px solid ${O};box-sizing:border-box;
     background:linear-gradient(#ff5a64,#d8242e);box-shadow:inset 0 12px 0 rgba(255,255,255,.25);display:flex;align-items:center;gap:6px;padding-left:6px}
  .shop img{width:36px} .shop span{color:#fff;font-size:22px;-webkit-text-stroke:4px ${O};paint-order:stroke fill}
  .qb{display:flex;align-items:center;gap:2px;width:142px;height:34px;border-radius:10px;border:3px solid ${O};box-sizing:border-box;
     box-shadow:inset 0 9px 0 rgba(255,255,255,.25);color:#fff;font-size:14px;-webkit-text-stroke:3px ${O};paint-order:stroke fill;padding-left:4px}
  </style>
  <div class="checker"></div>
  <div style="position:absolute;left:490px;top:8px;width:300px;height:34px;border-radius:16px;background:rgba(20,30,50,.75);border:2px solid ${O};display:flex;align-items:center;gap:6px;padding-left:8px;box-sizing:border-box">
    <img src="${img('Icon_Crown.png')}" style="width:28px"><span style="color:#8cff8c;font-size:19px;-webkit-text-stroke:3px ${O};paint-order:stroke fill">Best: 1,250 studs</span></div>
  <div class="shop"><img src="${img('Icon_Shop.png')}"><span>Shop</span></div>
  <div class="grid">${tiles.map(t => tile(t[0], t[1], t[2], t[0]==='Rebirth' ? '<b class="txt" style="right:3px;top:0;font-size:12px;-webkit-text-stroke:3px '+O+'">76%</b>' : t[0]==='Rewards' ? '<b style="position:absolute;right:2px;top:2px;width:18px;height:18px;border-radius:9px;background:#f05050;border:2px solid '+O+';color:#fff;font-size:12px;text-align:center;line-height:18px">!</b>' : '')).join('')}</div>
  <img src="${img('Icon_Rebirth.png')}" style="position:absolute;left:14px;top:458px;width:26px">
  <div class="txt" style="left:44px;top:458px;font-size:20px;color:#ff5a6e">3 Rebirths</div>
  <img src="${img('Icon_Sheets.png')}" style="position:absolute;left:12px;top:486px;width:34px">
  <div class="txt" style="left:50px;top:484px;font-size:30px;color:#ffd73c">20.8M</div>
  <div class="txt" style="left:16px;top:524px;font-size:16px;color:#78ff8c">x12.5 Sheets</div>
  <img src="${img('Icon_Settings.png')}" style="position:absolute;right:16px;top:14px;width:52px">
  <div class="txt" style="left:420px;top:612px;width:440px;text-align:center;font-size:18px">x12.5 Sheets per roll</div>
  <div style="position:absolute;left:420px;top:636px;width:440px;height:28px;border-radius:8px;background:#ebebf0;border:3px solid ${O};box-sizing:border-box;overflow:hidden">
    <div style="width:76%;height:100%;background:linear-gradient(#7cb8ff,#2a78e6)"></div>
    <div class="txt" style="left:8px;top:1px;font-size:17px">Rebirth 4</div><div class="txt" style="right:8px;top:1px;font-size:17px">19K / 25K</div></div>
  <div style="position:absolute;left:420px;top:670px;width:440px;display:flex;gap:6px;justify-content:center">
    <div class="qb" style="background:#ff961e">⚡ +Strength 1.2K</div><div class="qb" style="background:#ff961e">⚡ +Endurance 900</div><div class="qb" style="background:#aa50f0">⚡ Rainbow 25K</div></div>
  <div style="position:absolute;right:24px;bottom:24px;width:200px;height:70px;border-radius:14px;border:3px solid ${O};box-sizing:border-box;background:linear-gradient(#ff6b6b,#d8242e);box-shadow:inset 0 18px 0 rgba(255,255,255,.25);display:flex;align-items:center;gap:6px;padding-left:6px">
    <img src="${img('Icon_Launch.png')}" style="width:58px"><span style="color:#fff;font-size:34px;-webkit-text-stroke:5px ${O};paint-order:stroke fill">Launch!</span></div>
  <img src="${img('Icon_Luck.png')}" style="position:absolute;left:16px;bottom:16px;width:56px">
  <div class="txt" style="left:76px;bottom:38px;font-size:20px">2x Luck</div><div class="txt" style="left:84px;bottom:14px;font-size:20px">14:32</div>
  <img src="${img('Icon_Crown.png')}" style="position:absolute;left:600px;top:200px;width:80px">
  <img src="${img('Icon_Eggs.png')}" style="position:absolute;left:585px;top:262px;width:110px">
  `;
  const mock = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 2 });
  await mock.setContent(html);
  await mock.evaluate(() => document.fonts.ready);
  await mock.screenshot({ path: path.join(outDir, '..', 'Mockup.png') });

  // ===== a contact sheet of every image with its name =====
  const files = fs.readdirSync(outDir).filter(f => f.endsWith('.png')).sort();
  const sheet = `<style>${FONT_CSS} body{width:1280px;padding:20px;box-sizing:border-box;background:conic-gradient(#78cf55 25%,#62bb45 0 50%,#78cf55 0 75%,#62bb45 0) 0 0/80px 80px;}
   .g{display:flex;flex-wrap:wrap;gap:14px} .c{width:186px;background:rgba(25,50,95,.85);border:4px solid ${O};border-radius:18px;padding:8px;text-align:center}
   .c img{max-width:168px;height:120px;object-fit:contain} .c div{color:#fff;font-size:17px}</style>
   <div class="g">${files.map(f => `<div class="c"><img src="${img(f)}"><div>${f.replace('.png', '')}</div></div>`).join('')}</div>`;
  const sp = await browser.newPage({ viewport: { width: 1280, height: 400 }, deviceScaleFactor: 2 });
  await sp.setContent(sheet);
  await sp.evaluate(() => document.fonts.ready);
  await sp.screenshot({ path: path.join(outDir, '..', 'AllImages.png'), fullPage: true });
  await browser.close();
  console.log('rendered', files.length);
})();
