import React from 'react';
import {interpolateColors} from 'remotion';
import {C, F} from '../theme';
import {DISPLAY_H, DISPLAY_W, GestureState, Win, readout} from '../gesture';
import {FOX_PATH} from './Fox';

const mix = (t: number, a: string, b: string) => interpolateColors(t, [0, 1], [a, b]);

/* ---------------------------------------------------------------- display */

const SheetWindow: React.FC<{win: Win; active?: boolean}> = ({win, active = false}) => {
  const {x, y, w, h} = win;
  const rows = Math.max(0, Math.floor((h - 78) / 24));
  const cols = w > 470 ? 2 : 1;
  const side = w > 330 ? 84 : 0;
  const bodyX = x + side + 18;
  const bodyW = w - side - 36;
  return (
    <g>
      <rect
        x={x}
        y={y}
        width={w}
        height={h}
        rx={11}
        fill={C.sheet}
        stroke={C.ink}
        strokeWidth={active ? 2 : 1.4}
        opacity={active ? 1 : 0.5}
      />
      <g opacity={active ? 1 : 0.4}>
        <line x1={x} y1={y + 30} x2={x + w} y2={y + 30} stroke={C.ink} strokeWidth={1.2} opacity={0.5} />
        {[0, 1, 2].map((i) => (
          <circle key={i} cx={x + 17 + i * 15} cy={y + 15} r={4.2} fill="none" stroke={C.ink} strokeWidth={1.3} />
        ))}
        {side ? (
          <g>
            <line x1={x + side} y1={y + 30} x2={x + side} y2={y + h} stroke={C.crease} strokeWidth={1.2} />
            {Array.from({length: Math.min(6, Math.max(0, Math.floor((h - 56) / 22)))}).map((_, i) => (
              <rect key={i} x={x + 14} y={y + 46 + i * 22} width={i % 3 === 1 ? 42 : 56} height={7} rx={3.5} fill={C.crease} />
            ))}
          </g>
        ) : null}
        <rect x={bodyX} y={y + 48} width={Math.min(150, bodyW * 0.5)} height={11} rx={5.5} fill={C.ink} opacity={0.78} />
        {Array.from({length: rows}).map((_, r) =>
          Array.from({length: cols}).map((__, c) => {
            const colW = (bodyW - (cols - 1) * 22) / cols;
            const frac = [1, 0.86, 0.94, 0.62][(r + c * 2) % 4];
            return (
              <rect
                key={`${r}-${c}`}
                x={bodyX + c * (colW + 22)}
                y={y + 76 + r * 24}
                width={colW * frac}
                height={8}
                rx={4}
                fill={C.crease}
              />
            );
          }),
        )}
      </g>
    </g>
  );
};

const Hud: React.FC<{state: GestureState}> = ({state}) => {
  const o = Math.max(state.move, state.resize);
  if (o <= 0.01) return null;
  const resizing = state.resize > state.move;
  const {x, y, w, h} = state.win;
  const label = resizing ? readout(state.win) : 'Move';
  const pillW = resizing ? 178 : 112;
  const pillH = 40;
  const cx = x + w / 2;
  const top = y + h - 18 - pillH;
  const ix = cx - pillW / 2 + 24;
  const iy = top + pillH / 2;
  return (
    <g opacity={o}>
      <rect x={cx - pillW / 2} y={top} width={pillW} height={pillH} rx={pillH / 2} fill={C.ink} />
      <g stroke={C.paper} strokeWidth={2} fill="none" strokeLinecap="round" strokeLinejoin="round">
        {resizing ? (
          <path
            d={`M${ix - 7} ${iy - 7} L${ix + 7} ${iy + 7} M${ix - 7} ${iy - 1.5} V${iy - 7} H${ix - 1.5} M${ix + 7} ${iy + 1.5} V${iy + 7} H${ix + 1.5}`}
          />
        ) : (
          <path
            d={`M${ix - 8} ${iy} H${ix + 8} M${ix} ${iy - 8} V${iy + 8} M${ix - 3} ${iy - 5} L${ix} ${iy - 8} L${ix + 3} ${iy - 5} M${ix - 3} ${iy + 5} L${ix} ${iy + 8} L${ix + 3} ${iy + 5} M${ix - 5} ${iy - 3} L${ix - 8} ${iy} L${ix - 5} ${iy + 3} M${ix + 5} ${iy - 3} L${ix + 8} ${iy} L${ix + 5} ${iy + 3}`}
          />
        )}
      </g>
      <text
        x={cx + 15}
        y={top + pillH / 2 + 1}
        textAnchor="middle"
        dominantBaseline="middle"
        fontFamily={resizing ? F.mono : F.sans}
        fontWeight={500}
        fontSize={resizing ? 19 : 19}
        fill={C.paper}
      >
        {label}
      </text>
    </g>
  );
};

/** A schematic Mac display: menu bar, two resting windows and the one in hand. */
export const Display: React.FC<{
  x: number;
  y: number;
  width: number;
  state: GestureState;
  /** Fill the frame edge to edge: no rounded corners, no outline. */
  bare?: boolean;
}> = ({x, y, width, state, bare = false}) => {
  const height = (width * DISPLAY_H) / DISPLAY_W;
  const {win, ghost, ghostO, edges} = state;
  const lift = Math.max(state.move, state.resize);
  const edge = (o: number, x1: number, y1: number, x2: number, y2: number) =>
    o > 0.01 ? (
      <line x1={x1} y1={y1} x2={x2} y2={y2} stroke={C.seal} strokeWidth={4.5} strokeLinecap="round" opacity={o} />
    ) : null;
  const r = 11;
  return (
    <svg
      style={{position: 'absolute', left: x, top: y, overflow: 'visible'}}
      width={width}
      height={height}
      viewBox={`0 0 ${DISPLAY_W} ${DISPLAY_H}`}
    >
      <defs>
        <clipPath id="display-clip">
          <rect width={DISPLAY_W} height={DISPLAY_H} rx={bare ? 0 : 22} />
        </clipPath>
        <filter id="win-shadow" x="-30%" y="-30%" width="160%" height="170%">
          <feDropShadow dx="0" dy={8 + 10 * lift} stdDeviation={8 + 8 * lift} floodColor="#3a2a10" floodOpacity={0.14 + 0.08 * lift} />
        </filter>
      </defs>
      <rect width={DISPLAY_W} height={DISPLAY_H} rx={bare ? 0 : 22} fill={C.paperDeep} />
      <g clipPath="url(#display-clip)">
        <path d={`M0 0 L${DISPLAY_W} ${DISPLAY_H} M${DISPLAY_W} 0 L0 ${DISPLAY_H}`} stroke={C.crease} strokeWidth={1.5} opacity={0.8} />
        <path d={`M0 0 L${DISPLAY_W / 2} ${DISPLAY_H / 2} L0 ${DISPLAY_H} Z`} fill="#fff" opacity={0.2} />
        {/* menu bar, with Origami where it lives */}
        <rect width={DISPLAY_W} height={30} fill={C.paper} opacity={0.75} />
        {[0, 1, 2, 3].map((i) => (
          <rect key={i} x={26 + i * 52} y={12} width={i === 0 ? 30 : 38} height={6} rx={3} fill={C.ink} opacity={i === 0 ? 0.7 : 0.3} />
        ))}
        <g transform={`translate(${DISPLAY_W - 150} 6.5) scale(0.275)`}>
          <path d={FOX_PATH} fill={C.ink} fillRule="evenodd" />
        </g>
        {[0, 1, 2].map((i) => (
          <rect key={i} x={DISPLAY_W - 112 + i * 30} y={11} width={18} height={8} rx={4} fill={C.ink} opacity={0.3} />
        ))}
        <SheetWindow win={{x: 560, y: 70, w: 380, h: 250}} />
        <SheetWindow win={{x: 60, y: 392, w: 300, h: 190}} />
        {ghostO > 0.01 ? (
          <rect
            x={ghost.x}
            y={ghost.y}
            width={ghost.w}
            height={ghost.h}
            rx={r}
            fill="none"
            stroke={C.ink}
            strokeWidth={1.6}
            strokeDasharray="7 8"
            opacity={0.42 * ghostO}
          />
        ) : null}
        <g filter="url(#win-shadow)">
          <SheetWindow win={win} active />
        </g>
        {edge(edges.l, win.x, win.y + r, win.x, win.y + win.h - r)}
        {edge(edges.r, win.x + win.w, win.y + r, win.x + win.w, win.y + win.h - r)}
        {edge(edges.t, win.x + r, win.y, win.x + win.w - r, win.y)}
        {edge(edges.b, win.x + r, win.y + win.h, win.x + win.w - r, win.y + win.h)}
        <Hud state={state} />
      </g>
      {bare ? null : (
        <rect x={1.2} y={1.2} width={DISPLAY_W - 2.4} height={DISPLAY_H - 2.4} rx={21} fill="none" stroke={C.ink} strokeWidth={2.4} />
      )}
    </svg>
  );
};

/* --------------------------------------------------------------- trackpad */

export const Trackpad: React.FC<{
  x: number;
  y: number;
  width: number;
  state: GestureState;
}> = ({x, y, width, state}) => {
  const W = 480;
  const H = 320;
  return (
    <svg
      style={{position: 'absolute', left: x, top: y, overflow: 'visible'}}
      width={width}
      height={(width * H) / W}
      viewBox={`0 0 ${W} ${H}`}
    >
      <defs>
        <linearGradient id="pad-fill" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={C.sheet} />
          <stop offset="1" stopColor={C.paperMid} />
        </linearGradient>
      </defs>
      <rect x={1.5} y={1.5} width={W - 3} height={H - 3} rx={30} fill="url(#pad-fill)" stroke={C.ink} strokeWidth={3} />
      {state.fingers.map((fg, i) => {
        if (fg.p <= 0.01) return null;
        const px = fg.x * W;
        const py = fg.y * H;
        const ox = fg.ox * W;
        const oy = fg.oy * H;
        const far = Math.hypot(px - ox, py - oy) > 6;
        return (
          <g key={i} opacity={fg.p}>
            {far ? (
              <>
                <line x1={ox} y1={oy} x2={px} y2={py} stroke={C.seal} strokeWidth={3} strokeDasharray="2 9" strokeLinecap="round" opacity={0.6} />
                <circle cx={ox} cy={oy} r={20} fill="none" stroke={C.seal} strokeWidth={2.5} opacity={0.45} />
              </>
            ) : null}
            <circle cx={px} cy={py} r={46 - 8 * fg.p} fill={C.seal} opacity={0.16} />
            <circle cx={px} cy={py} r={24 * (0.6 + 0.4 * fg.p)} fill={C.seal} />
          </g>
        );
      })}
    </svg>
  );
};

/* --------------------------------------------------------------- key caps */

const GLYPHS: Record<string, React.ReactNode> = {
  option: <path d="M3 7h5.5l7 10H21 M14.5 7H21" />,
  command: (
    <path d="M18 3a3 3 0 0 0-3 3v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 0 0 0-6z" />
  ),
  shift: <path d="M12 3.5 3.5 12.5H8V20h8v-7.5h4.5z" />,
};

export const KeyCap: React.FC<{
  glyph: 'option' | 'command' | 'shift';
  size: number;
  pressed: number;
  label?: boolean;
}> = ({glyph, size, pressed, label = true}) => {
  const depth = size * 0.085;
  const face = mix(pressed, C.sheet, C.ink);
  const fg = mix(pressed, C.ink, C.paper);
  const stroke = Math.max(2, size * 0.026);
  return (
    <div style={{width: size, height: size + depth, position: 'relative'}}>
      <div
        style={{
          position: 'absolute',
          left: 0,
          top: depth,
          width: size,
          height: size,
          borderRadius: size * 0.2,
          background: C.ink,
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: 0,
          top: depth * pressed * 0.8,
          width: size,
          height: size,
          boxSizing: 'border-box',
          borderRadius: size * 0.2,
          background: face,
          border: `${stroke}px solid ${C.ink}`,
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          justifyContent: 'center',
          gap: size * 0.05,
        }}
      >
        <svg
          width={size * (label ? 0.42 : 0.5)}
          height={size * (label ? 0.42 : 0.5)}
          viewBox="0 0 24 24"
          fill="none"
          stroke={fg}
          strokeWidth={2}
          strokeLinecap="round"
          strokeLinejoin="round"
        >
          {GLYPHS[glyph]}
        </svg>
        {label ? (
          <div
            style={{
              fontFamily: F.sans,
              fontWeight: 500,
              fontSize: size * 0.15,
              letterSpacing: 0.2,
              color: fg,
              opacity: 0.82,
            }}
          >
            {glyph}
          </div>
        ) : null}
      </div>
    </div>
  );
};

export const KeyPair: React.FC<{
  x: number;
  y: number;
  size: number;
  pressed: number;
}> = ({x, y, size, pressed}) => (
  <div style={{position: 'absolute', left: x, top: y, display: 'flex', gap: size * 0.16}}>
    <KeyCap glyph="option" size={size} pressed={pressed} />
    <KeyCap glyph="command" size={size} pressed={pressed} />
  </div>
);
