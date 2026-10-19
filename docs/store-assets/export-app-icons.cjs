// Renders the PillCheck icon (same design as #icon-512 in play-store-graphics*.html)
// into launcher icons so the installed icon matches the Play store listing.
// Usage: node export-app-icons.cjs   (puppeteer required, same as export-store-png.cjs)
const puppeteer = require("puppeteer");
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;
const REPO = path.join(ROOT, "..", "..");
const RES = path.join(REPO, "android", "app", "src", "main", "res");

const GLYPH = `
<svg viewBox="0 0 220 220" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="40" y="95" width="140" height="52" rx="26" fill="#fffcf6"/>
  <rect x="40" y="95" width="70" height="52" rx="26" fill="#e6efee"/>
  <path d="M110 55 L130 85 L110 95 L90 85 Z" fill="#7eb8b0" opacity="0.9"/>
  <circle cx="110" cy="121" r="18" stroke="#1f4d4a" stroke-width="4" fill="none"/>
  <path d="M102 121 L108 127 L118 115" stroke="#1f4d4a" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>`;

const BG = `linear-gradient(145deg, #1a5c55 0%, #1f4d4a 45%, #0f2826 100%)`;
const SHINE = `radial-gradient(circle at 30% 25%, rgba(255,255,255,0.2), transparent 45%)`;

// layer: "full" (bg + glyph, square, no rounding), "bg", "fg" (glyph on transparent).
// glyphScale: glyph svg size relative to the canvas.
function html(size, layer, glyphScale) {
  const g = Math.round(size * glyphScale);
  const shadow = Math.round(size * (8 / 512));
  const blur = Math.round(size * (24 / 512));
  const showBg = layer !== "fg";
  const showGlyph = layer !== "bg";
  return `<!doctype html><html><head><style>
    html,body{margin:0;background:transparent}
    #icon{width:${size}px;height:${size}px;position:relative;overflow:hidden;display:grid;place-items:center;
      ${showBg ? `background:${BG};` : ""}}
    ${showBg ? `#icon::before{content:"";position:absolute;inset:0;background:${SHINE}}` : ""}
    #icon svg{position:relative;z-index:1;width:${g}px;height:${g}px;
      filter:drop-shadow(0 ${shadow}px ${blur}px rgba(0,0,0,0.25))}
  </style></head><body><div id="icon">${showGlyph ? GLYPH : ""}</div></body></html>`;
}

async function render(page, file, size, layer, glyphScale) {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  await page.setContent(html(size, layer, glyphScale));
  const el = await page.$("#icon");
  await el.screenshot({ path: file, type: "png", omitBackground: true });
  console.log(`OK ${path.relative(REPO, file)}`);
}

// Store icon: 220px glyph on a 512px canvas.
const STORE_SCALE = 220 / 512;
// Adaptive icons: 108dp canvas, ~72dp visible; keep the glyph the same size
// relative to the visible area as on the store icon.
const ADAPTIVE_SCALE = STORE_SCALE * (72 / 108);

const DENSITIES = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };

(async () => {
  const browser = await puppeteer.launch({ headless: true });
  const page = await browser.newPage();
  try {
    // Play store hi-res icon (full square; Play applies its own mask).
    for (const dir of ["png-en", "png-ko"]) {
      await render(page, path.join(ROOT, dir, "app-icon-512.png"), 512, "full", STORE_SCALE);
    }

    for (const [d, m] of Object.entries(DENSITIES)) {
      const dir = path.join(RES, `mipmap-${d}`);
      await render(page, path.join(dir, "ic_launcher.png"), 48 * m, "full", STORE_SCALE);
      await render(page, path.join(dir, "ic_launcher_background.png"), 108 * m, "bg", ADAPTIVE_SCALE);
      await render(page, path.join(dir, "ic_launcher_foreground.png"), 108 * m, "fg", ADAPTIVE_SCALE);
    }

    const ios = path.join(REPO, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset");
    const contents = JSON.parse(fs.readFileSync(path.join(ios, "Contents.json"), "utf8"));
    for (const img of contents.images) {
      if (!img.filename) continue;
      const px = Math.round(parseFloat(img.size) * parseInt(img.scale, 10));
      await render(page, path.join(ios, img.filename), px, "full", STORE_SCALE);
    }

    const web = path.join(REPO, "web");
    await render(page, path.join(web, "favicon.png"), 16, "full", STORE_SCALE);
    await render(page, path.join(web, "icons", "Icon-192.png"), 192, "full", STORE_SCALE);
    await render(page, path.join(web, "icons", "Icon-512.png"), 512, "full", STORE_SCALE);
    await render(page, path.join(web, "icons", "Icon-maskable-192.png"), 192, "full", ADAPTIVE_SCALE);
    await render(page, path.join(web, "icons", "Icon-maskable-512.png"), 512, "full", ADAPTIVE_SCALE);
  } finally {
    await browser.close();
  }
})();
