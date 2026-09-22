const puppeteer = require("puppeteer");
const fs = require("fs");
const path = require("path");

const ROOT = __dirname;

const JOBS = [
  {
    html: "play-store-graphics-en.html",
    outDir: path.join(ROOT, "png-en"),
  },
  {
    html: "play-store-graphics.html",
    outDir: path.join(ROOT, "png-ko"),
  },
];

const FILES = [
  ["feature-1024x500", "feature-graphic-1024x500.png"],
  ["icon-512", "app-icon-512.png"],
  ["slide-1", "screenshot-01.png"],
  ["slide-2", "screenshot-02.png"],
  ["slide-3", "screenshot-03.png"],
  ["slide-4", "screenshot-04.png"],
  ["slide-5", "screenshot-05.png"],
  ["slide-6", "screenshot-06.png"],
  ["slide-7", "screenshot-07.png"],
  ["slide-8", "screenshot-08.png"],
];

function fileUrl(p) {
  return "file:///" + p.replace(/\\/g, "/");
}

async function exportJob(browser, { html, outDir }) {
  fs.mkdirSync(outDir, { recursive: true });
  const page = await browser.newPage();
  await page.goto(fileUrl(path.join(ROOT, html)), {
    waitUntil: "networkidle0",
    timeout: 120000,
  });
  await page.evaluateHandle("document.fonts.ready");

  for (const [id, name] of FILES) {
    const el = await page.$(`#${id}`);
    if (!el) {
      throw new Error(`Missing #${id} in ${html}`);
    }
    await el.screenshot({ path: path.join(outDir, name), type: "png" });
    console.log(`OK ${path.join(outDir, name)}`);
  }
  await page.close();
}

(async () => {
  const browser = await puppeteer.launch({ headless: true });
  try {
    for (const job of JOBS) {
      await exportJob(browser, job);
    }
  } finally {
    await browser.close();
  }
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
