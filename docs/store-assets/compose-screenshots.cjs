// Composes real app captures (captures/<lang>/NN.png) into 1080x1920 Play screenshots:
// headline + capture inside a Galaxy S24+-style frame with an Android status bar and
// gesture bar. Captures are the app area only (1440x2948 = 384x786dp @3.75, S24+ minus
// system bars); the bars are drawn here in the screen's own colors, like a device capture.
// A full S24+ screen (1440x3120) exceeds Play's 2:1 aspect limit, hence the framing.
// Usage: node compose-screenshots.cjs   (puppeteer; set PUPPETEER_EXECUTABLE_PATH if needed)
const puppeteer = require("puppeteer");
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;

// One caption per capture; each must describe what that real screen shows.
const COPY = {
  ko: [
    ["사진 한 장으로 확인", "알약을 찍거나 갤러리에서 고르세요"],
    ["알약을 찾아 표시", "사진 속 알약 위치와 판정 상태를 보여 줘요"],
    ["식약처 사진과 비교", "내 사진과 공식 사진을 나란히"],
    ["선택은 직접", "후보가 여럿이면 실제 알약과 비교해 고르세요"],
    ["안전 정보 함께 보기", "식약처 DUR 주의 정보"],
    ["기기에만 기록", "계정 없이, 언제든 삭제"],
    ["참고용입니다", "복용 전 약사·의사와 확인하세요"],
    ["5개 언어 지원", "한국어 · English · 日本語 · 简体中文 · 繁體中文"],
  ],
  en: [
    ["One photo to check", "Take a photo or pick one from your gallery"],
    ["Pills found and marked", "See where each pill is and its result state"],
    ["Compare with MFDS photo", "Your photo next to the official image"],
    ["Your choice", "Several matches? Compare with your pill and pick"],
    ["Safety info included", "Korean MFDS DUR alerts"],
    ["On-device references", "No account, easy deletion"],
    ["Reference only", "Ask a pharmacist or doctor"],
    ["Five languages", "한국어 · English · 日本語 · 简体中文 · 繁體中文"],
  ],
};

const ICONS = `
  <svg class="ic" viewBox="0 0 24 24"><path d="M12 20.5 1.5 8.2a15.5 15.5 0 0 1 21 0z"/></svg>
  <svg class="ic" viewBox="0 0 24 24"><path d="M21 3v18H3z"/></svg>
  <span class="pct">100</span>
  <svg class="bat" viewBox="0 0 26 14"><rect x=".75" y=".75" width="22" height="12.5" rx="3.2" fill="none" stroke="currentColor" stroke-width="1.5"/><rect x="2.5" y="2.5" width="18.5" height="9" rx="1.8"/><rect x="24" y="4.5" width="1.6" height="5" rx=".8"/></svg>`;

function slide(img, [title, sub], i) {
  return `<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@500;700;800&family=Noto+Sans+JP:wght@500&family=Noto+Sans+SC:wght@500&family=Noto+Sans+TC:wght@500&family=Roboto:wght@500&display=swap" rel="stylesheet">
<style>
  html,body{margin:0}
  #slide{width:1080px;height:1920px;position:relative;overflow:hidden;
    font-family:"Noto Sans KR","Noto Sans JP","Noto Sans SC","Noto Sans TC",sans-serif;color:#f4f1ea;
    background:linear-gradient(160deg,#1f4d4a 0%,#143533 45%,#0b1c1b 100%)}
  #slide::before{content:"";position:absolute;inset:0;
    background:radial-gradient(circle at 20% 8%,rgba(126,184,176,.28),transparent 45%)}
  .head{position:absolute;left:84px;right:84px;top:110px}
  .num{font-size:26px;letter-spacing:.18em;color:#7eb8b0;font-weight:500}
  h2{margin:18px 0 0;font-size:72px;line-height:1.15;font-weight:800;letter-spacing:-.02em}
  p{margin:20px 0 0;font-size:34px;line-height:1.35;color:rgba(244,241,234,.78);font-weight:500}
  /* Galaxy S24+-style: flat aluminium rim, thin even bezel, centered punch-hole. */
  .phone{position:absolute;left:50%;top:420px;width:680px;transform:translateX(-50%);
    aspect-ratio:${1440 + 64} / ${3120 + 64};border-radius:66px;padding:5px;box-sizing:border-box;
    background:linear-gradient(135deg,#5b605f,#2a2d2d 30%,#43484a 60%,#1c1e1e);
    box-shadow:0 60px 120px rgba(0,0,0,.55),0 18px 40px rgba(0,0,0,.4)}
  .phone::before,.phone::after{content:"";position:absolute;right:-5px;width:5px;border-radius:0 3px 3px 0;
    background:linear-gradient(90deg,#3a3e3e,#5d6262)}
  .phone::before{top:300px;height:150px}   /* volume */
  .phone::after{top:490px;height:80px}     /* side key */
  .bezel{width:100%;height:100%;background:#050505;border-radius:61px;padding:10px;box-sizing:border-box}
  /* Screen = 832dp tall: 30dp status bar + 786dp app + 16dp gesture bar. */
  .screen{position:relative;width:100%;height:100%;border-radius:52px;overflow:hidden;
    display:flex;flex-direction:column;background:var(--top,#000)}
  .status{flex:0 0 ${(30 / 832) * 100}%;background:var(--top);color:var(--fg);position:relative;
    display:flex;align-items:center;justify-content:space-between;padding:0 7.5% 0 8%;
    font-family:Roboto,sans-serif;font-weight:500;font-size:19px;box-sizing:border-box}
  .status .r{display:flex;align-items:center;gap:6px}
  .ic{width:19px;height:19px;fill:currentColor}
  .bat{width:27px;height:14px;fill:currentColor}
  .pct{font-size:16px;margin-left:2px}
  .screen img{display:block;width:100%;flex:0 0 auto}
  .nav{flex:1 1 auto;background:var(--bottom);display:flex;align-items:center;justify-content:center}
  .nav i{display:block;width:21%;height:5px;border-radius:3px;background:var(--fgb);opacity:.55}
  .hole{position:absolute;top:1.15%;left:50%;width:4.2%;aspect-ratio:1;transform:translateX(-50%);
    border-radius:50%;background:radial-gradient(circle at 40% 40%,#1d2b33,#000 60%);
    box-shadow:0 0 0 1.5px #0d0d0d}
</style></head><body>
<div id="slide">
  <div class="head"><div class="num">0${i + 1} / 08</div><h2>${title}</h2><p>${sub}</p></div>
  <div class="phone"><div class="bezel"><div class="screen" id="screen">
    <div class="status"><span>12:30</span><span class="r">${ICONS}</span></div>
    <img id="cap" src="data:image/png;base64,${fs.readFileSync(img).toString("base64")}">
    <div class="nav"><i></i></div>
    <div class="hole"></div>
  </div></div></div>
</div>
<script>{
  // Status/gesture bars take the app's own edge colors; icons flip for light screens.
  const im = document.getElementById("cap");
  const done = () => {
    const c = document.createElement("canvas");
    c.width = im.naturalWidth; c.height = im.naturalHeight;
    const g = c.getContext("2d"); g.drawImage(im, 0, 0);
    const px = (x, y) => g.getImageData(x, y, 1, 1).data;
    const css = (d) => "rgb(" + d[0] + "," + d[1] + "," + d[2] + ")";
    const ink = (d) => (0.299 * d[0] + 0.587 * d[1] + 0.114 * d[2] > 140 ? "#1b1b1b" : "#f5f5f5");
    const t = px(4, 2), b = px(4, c.height - 3);
    const s = document.getElementById("screen").style;
    s.setProperty("--top", css(t)); s.setProperty("--fg", ink(t));
    s.setProperty("--bottom", css(b)); s.setProperty("--fgb", ink(b));
    window.__ready = true;
  };
  im.decode().then(done);
}</script></body></html>`;
}

(async () => {
  const browser = await puppeteer.launch({ headless: true });
  const page = await browser.newPage();
  try {
    for (const [lang, copy] of Object.entries(COPY)) {
      const dir = path.join(ROOT, "captures", lang);
      if (!fs.existsSync(dir)) continue;
      const out = path.join(ROOT, `png-${lang}`);
      for (let i = 0; i < copy.length; i++) {
        const n = String(i + 1).padStart(2, "0");
        const img = path.join(dir, `${n}.png`);
        if (!fs.existsSync(img)) { console.log(`skip ${lang}/${n}`); continue; }
        await page.setViewport({ width: 1080, height: 1920 });
        // setContent keeps the same window object, so clear the previous slide's flag.
        await page.evaluate(() => { window.__ready = false; });
        await page.setContent(slide(img, copy[i], i), { waitUntil: "load", timeout: 120000 });
        await page.evaluateHandle("document.fonts.ready");
        await page.waitForFunction("window.__ready === true");
        const el = await page.$("#slide");
        const file = path.join(out, `screenshot-${n}.png`);
        await el.screenshot({ path: file, type: "png" });
        console.log(`OK ${file}`);
      }
    }
  } finally {
    await browser.close();
  }
})();
