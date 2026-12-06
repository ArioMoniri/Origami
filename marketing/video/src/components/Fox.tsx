import React from 'react';
import {Easing, interpolate} from 'remotion';
import {C} from '../theme';

// Same outline as design/app-icon.svg (46.875 x 64 units).
export const FOX_PATH =
  'M16.7410714,20.2105263 L30.1339286,20.2105263 L36.8303571,3.36842105 L43.5267857,0 L46.875,6.73684211 L43.5267857,23.5789474 L46.875,43.7894737 L46.875,53.8947368 L23.4375,64 L0,53.8947368 L0,43.7894737 L3.34821429,23.5789474 L0,6.73684211 L3.34821429,0 L10.0446429,3.36842105 L16.7410714,20.2105263 Z M20.0892857,41.6842105 L20.7589286,44.2105263 L23.4375,45.4736842 L26.1160714,44.2105263 L26.7857143,41.6842105 L23.4375,40.4210526 L20.0892857,41.6842105 Z M36.8303571,42.1052632 L26.7857143,47.5789474 L20.0892857,47.5789474 L10.0446429,42.1052632 L20.0892857,53.0526316 L18.4151786,60.6315789 L23.4375,64 L28.4598214,60.6315789 L26.7857143,53.0526316 L36.8303571,42.1052632 Z';

/** The bare ink fox, for the menu bar and small marks. */
export const FoxMark: React.FC<{height: number; color?: string}> = ({
  height,
  color = C.ink,
}) => (
  <svg width={(height * 46.875) / 64} height={height} viewBox="0 0 46.875 64">
    <path d={FOX_PATH} fill={color} fillRule="evenodd" />
  </svg>
);

const superellipse = (n: number, steps = 128) => {
  let d = '';
  for (let i = 0; i <= steps; i++) {
    const t = (i / steps) * 2 * Math.PI;
    const c = Math.cos(t);
    const s = Math.sin(t);
    const x = 512 + 412 * Math.sign(c) * Math.pow(Math.abs(c), 2 / n);
    const y = 512 + 412 * Math.sign(s) * Math.pow(Math.abs(s), 2 / n);
    d += `${i ? 'L' : 'M'}${x.toFixed(1)} ${y.toFixed(1)}`;
  }
  return `${d}Z`;
};

const FOX_T = 'translate(319.8125 255.6) scale(8.2)';

/**
 * The icon's paper tile. `n` is the superellipse exponent (5 is the icon's
 * squircle, large values are a plain square sheet); `fox` runs 0..1 and folds
 * the ink fox open from its centre line.
 */
export const TileFace: React.FC<{
  size: number;
  n?: number;
  fox?: number;
  id?: string;
}> = ({size, n = 5, fox = 1, id = 'tile'}) => {
  const outline = superellipse(n);
  const half = (p: number) =>
    interpolate(p, [0, 1], [0, 1], {
      extrapolateLeft: 'clamp',
      extrapolateRight: 'clamp',
      easing: Easing.out(Easing.cubic),
    });
  const leftOpen = half(fox * 2);
  const rightOpen = half(fox * 2 - 0.7);
  return (
    <svg width={size} height={size} viewBox="100 100 824 824" style={{display: 'block'}}>
      <defs>
        <linearGradient id={`${id}-paper`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={C.paper} />
          <stop offset="1" stopColor={C.paperDeep} />
        </linearGradient>
        <linearGradient id={`${id}-ink`} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#2B2A28" />
          <stop offset="1" stopColor="#121211" />
        </linearGradient>
        <clipPath id={`${id}-clip`}>
          <path d={outline} />
        </clipPath>
        <clipPath id={`${id}-l`}>
          <rect x="0" y="0" width="512" height="1024" />
        </clipPath>
        <clipPath id={`${id}-r`}>
          <rect x="512" y="0" width="512" height="1024" />
        </clipPath>
      </defs>
      <path d={outline} fill={`url(#${id}-paper)`} />
      <g clipPath={`url(#${id}-clip)`}>
        <path
          d="M100 100 L924 924 M924 100 L100 924"
          stroke={C.crease}
          strokeWidth="2.5"
          opacity="0.55"
        />
        <path d="M512 100 V924 M100 512 H924" stroke={C.crease} strokeWidth="2.5" opacity="0.4" />
        <path d="M100 100 L512 512 L100 924 Z" fill="#fff" opacity="0.22" />
        <path d="M924 100 L512 512 L924 924 Z" fill="#8a7a5c" opacity="0.07" />
        <path d={outline} fill="none" stroke="#fff" strokeWidth="6" opacity="0.6" />
      </g>
      {leftOpen > 0 ? (
        <g clipPath={`url(#${id}-l)`}>
          <g transform={`translate(512 0) scale(${leftOpen} 1) translate(-512 0)`}>
            <path transform={FOX_T} d={FOX_PATH} fill={`url(#${id}-ink)`} fillRule="evenodd" />
          </g>
        </g>
      ) : null}
      {rightOpen > 0 ? (
        <g clipPath={`url(#${id}-r)`}>
          <g transform={`translate(512 0) scale(${rightOpen} 1) translate(-512 0)`}>
            <path transform={FOX_T} d={FOX_PATH} fill={`url(#${id}-ink)`} fillRule="evenodd" />
            {/* the right half is folded toward the light, as on the icon */}
            <path
              transform={FOX_T}
              d={FOX_PATH}
              fill="#fff"
              fillRule="evenodd"
              opacity={0.07 + 0.25 * (1 - rightOpen)}
            />
          </g>
        </g>
      ) : null}
    </svg>
  );
};

const BACK = '#E6DCC8';

const clamp01 = (v: number) => Math.min(1, Math.max(0, v));
const io = (f: number, a: number, b: number) =>
  interpolate(f, [a, b], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.bezier(0.5, 0, 0.2, 1),
  });

export const UNFOLD_FRAMES = 84;

/**
 * A sheet folded in four opens twice, its corners soften into the icon's
 * squircle and the fox folds open on it. Runs over UNFOLD_FRAMES frames.
 */
export const IconUnfold: React.FC<{frame: number; size: number}> = ({frame, size}) => {
  const S = size;
  const H = S / 2;
  const appear = io(frame, 0, 10);
  const a1 = io(frame, 8, 30); // right flap opens
  const a2 = io(frame, 28, 52); // lower half opens
  const round = io(frame, 48, 68);
  const fox = clamp01((frame - 56) / 26);
  const n = interpolate(round, [0, 1], [60, 5]);

  // Keep whatever is visible centred while the sheet grows.
  const dx = (H / 2) * (1 - a1);
  const dy = (H / 2) * (1 - a2);
  const shadow = `drop-shadow(0 ${S * 0.012}px ${S * 0.02}px rgba(58,42,16,${0.16 + 0.1 * round}))`;

  const flap1Deg = -180 * (1 - a1);
  const flap2Deg = 180 * (1 - a2);
  const shade = (deg: number) => 1 - 0.16 * Math.abs(Math.sin((deg * Math.PI) / 180));
  const opened = a2 >= 1;

  return (
    <div
      style={{
        width: S,
        height: S,
        position: 'relative',
        transform: `translate(${dx}px, ${dy}px) scale(${0.94 + 0.06 * appear})`,
        opacity: appear,
        filter: shadow,
        perspective: S * 3.2,
      }}
    >
      {opened ? (
        <TileFace size={S} n={n} fox={fox} id="unfold" />
      ) : (
        <>
          {/* upper half, revealed once the lower half starts to open */}
          {a2 > 0 ? (
            <div style={{position: 'absolute', left: 0, top: 0, width: S, height: H, overflow: 'hidden'}}>
              <TileFace size={S} n={60} fox={0} id="unfold-top" />
            </div>
          ) : null}
          {a2 <= 0 ? (
            <>
              <div
                style={{
                  position: 'absolute',
                  left: 0,
                  top: 0,
                  width: H,
                  height: H,
                  background: BACK,
                }}
              />
              <div
                style={{
                  position: 'absolute',
                  left: H,
                  top: 0,
                  width: H,
                  height: H,
                  background: BACK,
                  transformOrigin: 'left center',
                  transform: `rotateY(${flap1Deg}deg)`,
                  filter: `brightness(${shade(flap1Deg)})`,
                  borderLeft: `1px solid ${C.crease}`,
                }}
              />
            </>
          ) : (
            <div
              style={{
                position: 'absolute',
                left: 0,
                top: H,
                width: S,
                height: H,
                overflow: 'hidden',
                transformOrigin: 'center top',
                transform: `rotateX(${flap2Deg}deg)`,
                filter: `brightness(${shade(flap2Deg)})`,
                background: BACK,
              }}
            >
              {flap2Deg < 90 ? (
                <div style={{marginTop: -H}}>
                  <TileFace size={S} n={60} fox={0} id="unfold-bottom" />
                </div>
              ) : (
                <div
                  style={{
                    position: 'absolute',
                    left: H,
                    top: 0,
                    width: 1,
                    height: H,
                    background: C.crease,
                  }}
                />
              )}
            </div>
          )}
        </>
      )}
    </div>
  );
};
