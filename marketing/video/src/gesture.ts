import {Easing, interpolate} from 'remotion';

// The gesture diagrams are pure functions of the frame number: a timeline
// returns the keys, the fingers on the trackpad and the window frame, and the
// stage components draw that state. Edges follow fingers the way the app does:
// left/top follow the upper-left finger, right/bottom follow the lower-right one.

export type Finger = {
  x: number; // 0..1 across the trackpad
  y: number; // 0..1 down the trackpad
  ox: number; // where the finger landed
  oy: number;
  p: number; // presence, 0 lifted .. 1 touching
};

export type Win = {x: number; y: number; w: number; h: number};

export type GestureState = {
  keys: number; // 0 released .. 1 held
  fingers: Finger[];
  win: Win; // display units, the display is DISPLAY_W x DISPLAY_H
  ghost: Win;
  ghostO: number;
  move: number; // 0..1, the move gesture is active
  resize: number; // 0..1, the resize gesture is active
  edges: {l: number; t: number; r: number; b: number};
};

export const DISPLAY_W = 1000;
export const DISPLAY_H = 625;
// Display units travelled per unit of trackpad travel.
const KX = 1000;
const KY = 640;
// Display units to the points shown in the size readout.
export const PT = 1.6;

export const ease = Easing.bezier(0.45, 0, 0.2, 1);
const out = Easing.out(Easing.cubic);

export const seg = (f: number, a: number, b: number, e = ease) =>
  interpolate(f, [a, b], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: e,
  });

const pulse = (f: number, inA: number, inB: number, outA: number, outB: number) =>
  seg(f, inA, inB, out) * (1 - seg(f, outA, outB, out));

export const readout = (w: Win) =>
  `${Math.round(w.w * PT)} × ${Math.round(w.h * PT)}`;

const A: Win = {x: 96, y: 112, w: 360, h: 236};
const D = {x: 264, y: 112};
const S1 = {x: 0.24, y: 0.28};
const S1_END = {x: S1.x + D.x / KX, y: S1.y + D.y / KY};
const S2 = {x: S1_END.x + 0.17, y: S1_END.y + 0.2};

/**
 * README hero loop: move, add a second finger, spread, then pinch and slide
 * back to where it started. Frame 0 and frame `LOOP_FRAMES` are identical.
 */
export const LOOP_FRAMES = 240;

export const loopTimeline = (f: number): GestureState => {
  const keys = pulse(f, 6, 14, 222, 232);
  const m = seg(f, 28, 78);
  const spread = seg(f, 100, 150);
  const back = seg(f, 162, 208);

  const p1 = pulse(f, 20, 26, 210, 216);
  const p2 = pulse(f, 86, 92, 210, 216);

  // Upper-left finger: drags, spreads up and left, then returns to its start.
  const d1 = {x: -0.1 * spread, y: -0.11 * spread};
  const f1 = {
    x: S1.x + (D.x / KX) * m + d1.x * (1 - back) - (D.x / KX) * back,
    y: S1.y + (D.y / KY) * m + d1.y * (1 - back) - (D.y / KY) * back,
  };
  // Lower-right finger: lands, spreads down and right, then follows back.
  const d2 = {x: 0.14 * spread, y: 0.13 * spread};
  const f2 = {
    x: S2.x + d2.x * (1 - back) - (D.x / KX) * back,
    y: S2.y + d2.y * (1 - back) - (D.y / KY) * back,
  };

  const left = A.x + (f1.x - S1.x) * KX;
  const top = A.y + (f1.y - S1.y) * KY;
  const right = A.x + D.x * m + A.w + (f2.x - S2.x) * KX;
  const bottom = A.y + D.y * m + A.h + (f2.y - S2.y) * KY;

  const resize = pulse(f, 92, 98, 208, 214);
  // Once the second finger lands, travel is measured from that moment.
  const regrip = seg(f, 84, 92);
  return {
    keys,
    fingers: [
      {...f1, ox: S1.x + (S1_END.x - S1.x) * regrip, oy: S1.y + (S1_END.y - S1.y) * regrip, p: p1},
      {...f2, ox: S2.x, oy: S2.y, p: p2},
    ],
    win: {x: left, y: top, w: right - left, h: bottom - top},
    ghost: A,
    ghostO: pulse(f, 30, 40, 200, 212),
    move: pulse(f, 28, 34, 86, 92),
    resize,
    edges: {l: resize, t: resize, r: resize, b: resize},
  };
};

/**
 * Launch film: one continuous take. Move, lift, then a resize that first grows
 * every edge and then pulls out the right edge alone while one finger rests.
 */
export const LAUNCH_GESTURE_FRAMES = 320;
export const LAUNCH_RESIZE_AT = 124;

export const launchTimeline = (f: number): GestureState => {
  const B: Win = {x: A.x + D.x, y: A.y + D.y, w: A.w, h: A.h};
  const keys = Math.max(pulse(f, 14, 22, 104, 112), pulse(f, 134, 142, 296, 306));
  const m = seg(f, 34, 86);
  const pMove = pulse(f, 26, 32, 96, 102);

  const R1 = {x: 0.4, y: 0.4};
  const R2 = {x: 0.58, y: 0.6};
  const pRes = pulse(f, 146, 152, 284, 290);
  const spread = seg(f, 158, 204);
  const side = seg(f, 222, 262);
  const r1 = {x: R1.x - 0.12 * spread, y: R1.y - 0.11 * spread};
  const r2 = {x: R2.x + 0.12 * spread + 0.14 * side, y: R2.y + 0.11 * spread};

  const left = B.x + (r1.x - R1.x) * KX;
  const top = B.y + (r1.y - R1.y) * KY;
  const right = B.x + B.w + (r2.x - R2.x) * KX;
  const bottom = B.y + B.h + (r2.y - R2.y) * KY;

  const moving = f < LAUNCH_RESIZE_AT;
  const resize = pulse(f, 152, 158, 280, 288);
  const all = resize * (1 - seg(f, 208, 220, out));
  const onlyRight = resize * seg(f, 214, 224, out);
  return {
    keys,
    fingers: moving
      ? [
          {
            x: S1.x + (D.x / KX) * m,
            y: S1.y + (D.y / KY) * m,
            ox: S1.x,
            oy: S1.y,
            p: pMove,
          },
        ]
      : [
          {...r1, ox: R1.x, oy: R1.y, p: pRes},
          {...r2, ox: R2.x, oy: R2.y, p: pRes},
        ],
    win: moving
      ? {x: A.x + D.x * m, y: A.y + D.y * m, w: A.w, h: A.h}
      : {x: left, y: top, w: right - left, h: bottom - top},
    ghost: moving ? A : B,
    ghostO: moving ? pulse(f, 34, 44, 100, 112) : pulse(f, 158, 168, 284, 296),
    move: pulse(f, 34, 40, 96, 102),
    resize,
    edges: {l: all, t: all, r: Math.max(all, onlyRight), b: all},
  };
};
