#!/usr/bin/env node
// Writes app-store-screenshots.json for the Origami Mac deck and the creative
// header. Real captures from docs/media/ are used when they exist; a slide
// whose capture is missing falls back to the drawn stand-in desktop
// (public/screenshots/standin/, rendered by marketing/video/scripts/stills.sh).
import {execFileSync} from 'node:child_process';
import {copyFileSync, existsSync, mkdirSync, writeFileSync} from 'node:fs';
import {dirname, join} from 'node:path';
import {fileURLToPath} from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..');
const media = join(root, '..', '..', 'docs', 'media');
const macDir = join(root, 'public', 'screenshots', 'apple', 'mac', 'en');
mkdirSync(macDir, {recursive: true});

const used = [];
// First existing capture wins; otherwise the stand-in.
const pick = (candidates, standin) => {
  for (const name of candidates) {
    const from = join(media, name);
    if (existsSync(from)) {
      copyFileSync(from, join(macDir, name));
      used.push(name);
      return `/screenshots/apple/mac/{locale}/${name}`;
    }
  }
  return `/screenshots/standin/${standin}.png`;
};

// A mid-resize frame of the real screen recording, as a second desktop shot.
const demoFrame = () => {
  const video = join(media, 'demo.mp4');
  if (!existsSync(video)) return null;
  try {
    execFileSync('ffmpeg', ['-v', 'error', '-y', '-ss', '4', '-i', video, '-frames:v', '1', join(macDir, 'demo-resize.png')]);
    used.push('demo.mp4 (frame at 4 s)');
    return '/screenshots/apple/mac/{locale}/demo-resize.png';
  } catch {
    return null;
  }
};

const en = (text) => ({en: text});
const W = 2880;
const H = 1800;
const ground = (w, h, src = '/art/ground.png') => ({
  id: 'ground',
  src,
  fit: 'cover',
  transform: {x: 0, y: 0, width: w, height: h, zIndex: 0},
});
const seal = (x, y, size = 150) => ({
  id: 'icon',
  src: '/app-icon.png',
  fit: 'contain',
  transform: {x, y, width: size, height: size, zIndex: 30},
});

const settingsPath = pick(['fullscreen-3.png', 'settings-gestures.png', 'settings-general.png'], '');
const settings = settingsPath.includes('/standin/') ? null : settingsPath;

const mac = [
  {
    id: 'mac-hero',
    layout: 'hero',
    label: en('ORIGAMI FOR MAC'),
    headline: en('Resize a window\nlike a photo.'),
    screenshot: pick(['fullscreen-2.png', 'fullscreen-1.png'], 'resize'),
    imageElements: [ground(W, H)],
  },
  {
    id: 'mac-move',
    layout: 'split-landscape',
    label: en('MOVE'),
    headline: en('Move it from\nanywhere.'),
    screenshot: pick(['fullscreen-1.png'], 'move'),
    imageElements: [ground(W, H)],
  },
  {
    id: 'mac-edges',
    layout: 'device-top',
    label: en('ALL FOUR EDGES'),
    headline: en('Every edge follows\nyour fingers.'),
    screenshot: demoFrame() ?? pick(['hud.png'], 'spread'),
    inverted: true,
  },
  // With a Settings capture this slide sells the configurable keys; without
  // one it stays on something the stand-in can honestly show.
  settings
    ? {
        id: 'mac-tune',
        layout: 'split-landscape',
        label: en('YOURS TO TUNE'),
        headline: en('Pick the keys\nyou hold.'),
        screenshot: settings,
        imageElements: [ground(W, H)],
      }
    : {
        id: 'mac-one-edge',
        layout: 'split-landscape',
        label: en('ONE SIDE AT A TIME'),
        headline: en('Rest one finger.\nPull one edge.'),
        screenshot: '/screenshots/standin/edge.png',
        imageElements: [ground(W, H)],
      },
  {
    id: 'mac-free',
    layout: 'no-device',
    label: en('FREE · OPEN SOURCE · GPL-3.0'),
    headline: en('One small app.\nNo price tag.'),
    screenshot: '',
    imageElements: [ground(W, H), seal(W / 2 - 130, 250, 260)],
  },
];

// Creative header, 3840 x 1646. Copy and art stay inside Apple's art safe
// area (x 1097-2743, y 493-1154); the paper ground fills the rest.
const header = [
  {
    id: 'creative-header',
    layout: 'no-device',
    label: {},
    headline: {},
    screenshot: '',
    textElements: [
      {
        id: 'label',
        text: en('FREE AND OPEN SOURCE FOR MAC'),
        transform: {x: 1104, y: 672, width: 860, height: 44, zIndex: 31},
        fontSize: 28,
        fontWeight: 600,
        color: '#C2472D',
        align: 'left',
      },
      {
        id: 'line',
        text: en('Windows that follow\nyour fingers.'),
        transform: {x: 1100, y: 724, width: 900, height: 210, zIndex: 32},
        fontSize: 82,
        fontWeight: 500,
        color: '#1C1B1A',
        align: 'left',
      },
      {
        id: 'sub',
        text: en('Hold two keys, then drag or pinch.'),
        transform: {x: 1104, y: 950, width: 860, height: 56, zIndex: 33},
        fontSize: 36,
        fontWeight: 500,
        color: '#5E584E',
        align: 'left',
      },
    ],
    imageElements: [
      ground(3840, 1646, '/art/ground-wide.png'),
      seal(1096, 520, 124),
      {
        id: 'diagram',
        src: '/art/diagram.png',
        fit: 'contain',
        transform: {x: 1990, y: 580, width: 753, height: 490, zIndex: 20},
      },
    ],
  },
];

const project = {
  schemaVersion: 3,
  appName: 'Origami',
  themeId: 'origami-paper',
  fontId: 'self-hosted',
  importedFont: {src: '/fonts/imported/5613e2fc8377392c.woff2', format: 'woff2', name: 'Newsreader'},
  connectedCanvas: false,
  locales: ['en'],
  locale: 'en',
  device: 'mac',
  orientation: 'landscape',
  appIcon: '/app-icon.png',
  scene: {
    backdrop: 'solid',
    span: false,
    decoration: 'none',
    shadow: 34,
    glow: 0,
    tilt: 0,
    headlineWeight: 500,
    headlineScale: 1,
    headlineCase: 'as-typed',
    captionAlign: 'auto',
  },
  slidesByDevice: {mac, 'creative-header': header},
};

writeFileSync(join(root, 'app-store-screenshots.json'), `${JSON.stringify(project, null, 2)}\n`);
console.log(
  used.length
    ? `deck written with real captures: ${used.join(', ')}`
    : 'deck written with stand-in desktops (no captures in docs/media yet)',
);
