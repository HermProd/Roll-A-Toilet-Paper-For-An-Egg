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
  await shot(LOGO, 'Logo.png');
  await shot(frame(256, 96, '#7cc2ff', '#2a78e6', 30), 'Button_Blue.png');
  await shot(frame(256, 96, '#ff7b7b', '#d8242e', 30), 'Button_Red.png');
  await shot(frame(256, 96, '#8ff07a', '#2fa83a', 30), 'Button_Green.png');
  await shot(frame(256, 96, '#ffe37a', '#ffa800', 30), 'Button_Gold.png');
  await shot(frame(256, 256, '#ffffff', '#efe9dc', 36), 'Panel.png');
  await shot(frame(256, 128, '#2f5fa8', '#183a72', 30, O), 'Banner.png');

  // ===== the mockup: a game screen using these images =====
  const img = f => `data:image/png;base64,${fs.readFileSync(path.join(outDir, f)).toString('base64')}`;
  const side = [['Pets', 'Pets'], ['Eggs', 'Eggs'], ['Upgrades', 'Upgrades'], ['Paper', 'Paper'], ['Index', 'Index'], ['Shop', 'Shop'], ['Rewards', 'Rewards'], ['Achievements', 'Achievements']];
  const pill = (bg, icon, text, w, h, fs) => `<div class="pill" style="width:${w}px;height:${h}px;background-image:url(${img(bg)})">
     <img src="${img('Icon_' + icon + '.png')}" style="height:${h * 0.95}px"><span style="font-size:${fs}px">${text}</span></div>`;
  const html = `<style>${FONT_CSS}
  body{width:1280px;height:720px;position:relative;overflow:hidden;
    background:linear-gradient(#7fd0ff 0%,#bfe9ff 38%,#8fdc6a 38.2%,#5fbf45 100%);}
  .checker{position:absolute;left:0;right:0;top:274px;bottom:0;
    background:conic-gradient(#78cf55 25%,#62bb45 0 50%,#78cf55 0 75%,#62bb45 0) 0 0/120px 60px;
    transform:perspective(500px) rotateX(55deg);transform-origin:top;opacity:.95}
  .pill{position:relative;display:flex;align-items:center;gap:8px;background-size:100% 100%;padding-left:6px;box-sizing:border-box}
  .pill span{color:#fff;-webkit-text-stroke:6px ${O};paint-order:stroke fill}
  .txt{position:absolute;color:#fff;-webkit-text-stroke:7px ${O};paint-order:stroke fill}
  </style>
  <div class="checker"></div>
  <img src="${img('Banner.png')}" style="position:absolute;left:380px;top:8px;width:520px;height:110px">
  <img src="${img('Logo.png')}" style="position:absolute;left:430px;top:2px;width:300px">
  <img src="${img('Icon_Launch.png')}" style="position:absolute;left:390px;top:20px;width:64px;display:none">
  <div class="txt" style="left:735px;top:30px;font-size:24px;color:#ffe377">BEST</div>
  <div class="txt" style="left:735px;top:60px;font-size:26px">1,250</div>
  <div class="pill" style="position:absolute;left:16px;top:64px;width:230px;height:66px;background-image:url(${img('Banner.png')})"><img src="${img('Icon_Sheets.png')}" style="height:60px"><span style="font-size:34px">12.5K</span></div>
  ${side.map((s, i) => `<div style="position:absolute;left:16px;top:${150 + i * 60}px">${pill('Button_Blue.png', s[0], s[1], 230, 56, s[1].length > 9 ? 22 : 27)}</div>`).join('')}
  <div style="position:absolute;right:16px;top:16px">${pill('Button_Red.png', 'Rebirth', 'Rebirth', 200, 58, 28)}</div>
  <div style="position:absolute;right:16px;top:82px">${pill('Button_Blue.png', 'Worlds', 'Worlds', 200, 52, 26)}</div>
  <div style="position:absolute;right:16px;top:142px">${pill('Button_Green.png', 'Auto', 'Auto', 200, 52, 26)}</div>
  <img src="${img('Icon_Settings.png')}" style="position:absolute;right:228px;top:18px;width:54px">
  <div style="position:absolute;left:340px;top:560px;width:600px;height:56px;border-radius:30px;border:6px solid #fff;outline:3px solid ${O};
     background:linear-gradient(90deg,#ff3232,#ff961e 18%,#ffe628 32%,#46dc50 44%,#28e6dc 50%,#46dc50 56%,#ffe628 68%,#ff961e 82%,#ff3232)"></div>
  <div class="txt" style="left:690px;top:520px;font-size:44px">▼</div>
  <div class="txt" style="left:540px;top:625px;font-size:40px">Power: 100%</div>
  <div style="position:absolute;right:24px;bottom:24px">${pill('Button_Red.png', 'Launch', 'Launch!', 260, 90, 44)}</div>
  <img src="${img('Icon_Luck.png')}" style="position:absolute;left:16px;bottom:16px;width:72px">
  <div class="txt" style="left:94px;bottom:46px;font-size:28px">2x Luck</div>
  <div class="txt" style="left:110px;bottom:14px;font-size:28px">14:32</div>
  <img src="${img('Icon_Crown.png')}" style="position:absolute;left:600px;top:170px;width:90px">
  <img src="${img('Icon_Eggs.png')}" style="position:absolute;left:585px;top:240px;width:120px">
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
