#!/usr/bin/env node
// Copies the real app captures from docs/media/ into public/captures/ and
// writes public/captures/manifest.json. The compositions read that manifest:
// with no captures they fall back to the drawn stand-in desktop.
import {execFileSync} from 'node:child_process';
import {copyFileSync, existsSync, mkdirSync, openSync, readSync, closeSync, writeFileSync} from 'node:fs';
import {dirname, join} from 'node:path';
import {fileURLToPath} from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const source = join(here, '..', '..', '..', 'docs', 'media');
const target = join(here, '..', 'public', 'captures');
mkdirSync(target, {recursive: true});

const IMAGES = [
  'hud.png',
  'settings-gestures.png',
  'onboarding-1.png',
  'menu.png',
  'settings-general.png',
  'onboarding-2.png',
  'onboarding-3.png',
  'settings-about.png',
  'dmg.png',
  'fullscreen-1.png',
  'fullscreen-2.png',
  'fullscreen-3.png',
];
const VIDEO = 'demo.mp4';

const pngSize = (file) => {
  const fd = openSync(file, 'r');
  const buf = Buffer.alloc(24);
  readSync(fd, buf, 0, 24, 0);
  closeSync(fd);
  return {width: buf.readUInt32BE(16), height: buf.readUInt32BE(20)};
};

const manifest = {video: null, images: []};

for (const name of IMAGES) {
  const from = join(source, name);
  if (!existsSync(from)) continue;
  copyFileSync(from, join(target, name));
  manifest.images.push({file: name, ...pngSize(from)});
}

const video = join(source, VIDEO);
if (existsSync(video)) {
  copyFileSync(video, join(target, VIDEO));
  try {
    const out = execFileSync('ffprobe', [
      '-v', 'error', '-select_streams', 'v:0',
      '-show_entries', 'stream=width,height:format=duration',
      '-of', 'json', video,
    ]).toString();
    const info = JSON.parse(out);
    manifest.video = {
      file: VIDEO,
      width: info.streams[0].width,
      height: info.streams[0].height,
      seconds: Number(info.format.duration),
    };
  } catch {
    console.warn('ffprobe not available: demo.mp4 copied but not listed in the manifest');
  }
}

writeFileSync(join(target, 'manifest.json'), `${JSON.stringify(manifest, null, 2)}\n`);
console.log(
  `captures: ${manifest.images.length} image(s), ${manifest.video ? 'demo video' : 'no video'}` +
    (manifest.images.length || manifest.video ? '' : ' (compositions will use the drawn stand-in)'),
);
