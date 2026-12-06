#!/usr/bin/env node
// Headless export: starts the editor, presses "Export bundle" for the Mac deck
// and the creative header, and unpacks the PNGs into export/.
// Needs Playwright with a Chromium build (npm i -D playwright, or a global one).
const {spawn} = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');
const JSZip = require('jszip');
const {chromium} = require('playwright');

const root = path.join(__dirname, '..');
const projectFile = path.join(root, 'app-store-screenshots.json');
const outDir = path.join(root, 'export');
const PORT = Number(process.env.PORT || 3111);
const DEVICES = ['mac', 'creative-header'];
// Mac sizes kept in the repo; the bundle also holds 2560x1600 and 1440x900.
const KEEP = new Set(['2880x1800', '1280x800', '3840x1646']);

const waitForServer = async (url) => {
  for (let i = 0; i < 120; i++) {
    try {
      const res = await fetch(url);
      if (res.ok) return;
    } catch {}
    await new Promise((r) => setTimeout(r, 1000));
  }
  throw new Error('editor did not start');
};

(async () => {
  const original = fs.readFileSync(projectFile, 'utf8');
  const server = spawn('npx', ['next', 'dev', '-p', String(PORT)], {cwd: root, stdio: 'ignore', detached: true});
  const browser = await chromium.launch();
  try {
    await waitForServer(`http://localhost:${PORT}`);
    fs.mkdirSync(outDir, {recursive: true});
    for (const device of DEVICES) {
      const project = JSON.parse(original);
      project.device = device;
      fs.writeFileSync(projectFile, `${JSON.stringify(project, null, 2)}\n`);

      const context = await browser.newContext({acceptDownloads: true, viewport: {width: 1600, height: 1000}});
      const page = await context.newPage();
      await page.goto(`http://localhost:${PORT}`, {waitUntil: 'networkidle'});
      await page.evaluate(() => document.fonts.ready);
      const button = page.getByRole('button', {name: 'Export bundle'});
      await button.waitFor({timeout: 120000});
      await page.waitForTimeout(2500);
      const [download] = await Promise.all([
        page.waitForEvent('download', {timeout: 600000}),
        button.click(),
      ]);
      const zipPath = path.join(outDir, `${device}.zip`);
      await download.saveAs(zipPath);
      const zip = await JSZip.loadAsync(fs.readFileSync(zipPath));
      for (const [name, entry] of Object.entries(zip.files)) {
        if (entry.dir) continue;
        // <platform>/<device>/<WxH>/<locale>/NN-layout.png -> <device>/<WxH>/NN-layout.png
        const parts = name.split('/');
        const size = parts[2];
        if (!KEEP.has(size)) continue;
        const target = path.join(outDir, device, size, parts[parts.length - 1]);
        fs.mkdirSync(path.dirname(target), {recursive: true});
        fs.writeFileSync(target, await entry.async('nodebuffer'));
        console.log(path.relative(root, target));
      }
      fs.rmSync(zipPath);
      await context.close();
    }
  } finally {
    await browser.close();
    try {
      process.kill(-server.pid);
    } catch {}
    // The editor autosaves while it is open; put the generated deck back.
    fs.writeFileSync(projectFile, original);
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
