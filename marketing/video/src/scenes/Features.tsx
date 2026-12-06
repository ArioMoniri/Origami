import React from 'react';
import {AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';
import {C, F} from '../theme';
import {FOX_PATH} from '../components/Fox';
import {ramp, rise} from './common';

const W = 360;
const H = 200;

const MiniKey: React.FC<{x: number; on: number; children: React.ReactNode}> = ({x, on, children}) => {
  const fill = on > 0.5 ? C.ink : C.sheet;
  const fg = on > 0.5 ? C.paper : C.ink;
  const dy = 5 * on;
  return (
    <g transform={`translate(${x} 62)`}>
      <rect x={0} y={7} width={70} height={70} rx={14} fill={C.ink} />
      <rect x={1.25} y={dy + 1.25} width={67.5} height={67.5} rx={13} fill={fill} stroke={C.ink} strokeWidth={2.5} />
      <g
        transform={`translate(${35 - 15} ${dy + 35 - 15}) scale(1.25)`}
        fill="none"
        stroke={fg}
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        {children}
      </g>
    </g>
  );
};

const KeysArt: React.FC<{f: number}> = ({f}) => {
  // The default pair, then a different pair chosen in Settings.
  const swap = ramp(f, 54, 66);
  return (
    <svg viewBox={`0 0 ${W} ${H}`} width="100%" height="100%">
      <MiniKey x={18} on={swap}>
        <path d="M6 15l6-6 6 6" />
      </MiniKey>
      <MiniKey x={102} on={1}>
        <path d="M3 7h5.5l7 10H21 M14.5 7H21" />
      </MiniKey>
      <MiniKey x={186} on={0}>
        <path d="M12 3.5 3.5 12.5H8V20h8v-7.5h4.5z" />
      </MiniKey>
      <MiniKey x={270} on={1 - swap}>
        <path d="M18 3a3 3 0 0 0-3 3v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 0 0 0-6z" />
      </MiniKey>
    </svg>
  );
};

const SnapArt: React.FC<{f: number; fps: number}> = ({f, fps}) => {
  const drag = ramp(f, 30, 56);
  const snap = spring({frame: f - 60, fps, config: {damping: 22, stiffness: 190}});
  const from = {x: 150, y: 64, w: 130, h: 84};
  const edge = {x: 26, y: 58, w: 130, h: 84};
  const half = {x: 36, y: 36, w: 142, h: 146};
  const mid = {
    x: interpolate(drag, [0, 1], [from.x, edge.x]),
    y: interpolate(drag, [0, 1], [from.y, edge.y]),
    w: from.w,
    h: from.h,
  };
  const r = {
    x: interpolate(snap, [0, 1], [mid.x, half.x]),
    y: interpolate(snap, [0, 1], [mid.y, half.y]),
    w: interpolate(snap, [0, 1], [mid.w, half.w]),
    h: interpolate(snap, [0, 1], [mid.h, half.h]),
  };
  return (
    <svg viewBox={`0 0 ${W} ${H}`} width="100%" height="100%">
      <rect x={30} y={14} width={300} height={174} rx={14} fill={C.paperDeep} stroke={C.ink} strokeWidth={2.5} />
      <rect x={31.5} y={15.5} width={297} height={16} rx={6} fill={C.paper} opacity={0.8} />
      <line x1={180} y1={36} x2={180} y2={182} stroke={C.crease} strokeWidth={1.5} strokeDasharray="4 6" />
      <rect x={r.x} y={r.y} width={r.w} height={r.h} rx={8} fill={C.sheet} stroke={C.ink} strokeWidth={2.2} />
      <line x1={r.x} y1={r.y + 18} x2={r.x + r.w} y2={r.y + 18} stroke={C.ink} strokeWidth={1.2} opacity={0.5} />
      {[0, 1, 2].map((i) => (
        <circle key={i} cx={r.x + 11 + i * 10} cy={r.y + 9} r={2.8} fill="none" stroke={C.ink} strokeWidth={1.2} />
      ))}
      {[0, 1, 2].map((i) => (
        <rect key={i} x={r.x + 12} y={r.y + 32 + i * 16} width={(r.w - 24) * [0.9, 0.7, 0.8][i]} height={6} rx={3} fill={C.crease} />
      ))}
    </svg>
  );
};

const MenuArt: React.FC<{f: number}> = ({f}) => {
  const open = ramp(f, 30, 42);
  const pick = ramp(f, 58, 66);
  const rows = ['Pause Origami', 'Settings…', 'How It Works'];
  return (
    <svg viewBox={`0 0 ${W} ${H}`} width="100%" height="100%">
      <rect x={20} y={12} width={320} height={34} rx={10} fill={C.paperDeep} stroke={C.ink} strokeWidth={2.5} />
      {[0, 1].map((i) => (
        <rect key={i} x={266 + i * 30} y={25} width={18} height={8} rx={4} fill={C.ink} opacity={0.3} />
      ))}
      <rect x={216} y={15} width={34} height={28} rx={7} fill={C.ink} opacity={0.1 * open} />
      <g transform="translate(225.5 18.5) scale(0.33)" opacity={1 - 0.55 * pick}>
        <path d={FOX_PATH} fill={C.ink} fillRule="evenodd" />
      </g>
      <g opacity={open} transform={`translate(0 ${(1 - open) * -8})`}>
        <rect x={96} y={54} width={236} height={132} rx={12} fill={C.sheet} stroke={C.ink} strokeWidth={2.2} />
        <rect x={104} y={62} width={220} height={36} rx={8} fill={C.ink} opacity={pick} />
        {rows.map((t, i) => (
          <text
            key={t}
            x={118}
            y={86 + i * 40 + (i > 0 ? 4 : 0)}
            fontFamily={F.sans}
            fontWeight={500}
            fontSize={18}
            fill={i === 0 && pick > 0.5 ? C.paper : C.ink}
          >
            {t}
          </text>
        ))}
        <line x1={108} y1={104} x2={320} y2={104} stroke={C.crease} strokeWidth={1.5} />
      </g>
    </svg>
  );
};

const CARDS = [
  {
    title: 'Choose your keys',
    body: 'Option and Command by default. Pick any modifiers that suit your shortcuts.',
  },
  {
    title: 'Snap to edges',
    body: 'Optional. Let go at an edge to fill a half, a quarter or the whole screen.',
  },
  {
    title: 'Pause any time',
    body: 'Pause from the menu bar, or list the apps Origami should leave alone.',
  },
];

export const Features: React.FC<{pace?: number}> = ({pace = 1}) => {
  const f = useCurrentFrame() * pace;
  const {width, height, fps} = useVideoConfig();
  const portrait = height > width;
  const u = portrait ? width / 1080 : width / 1920;
  const head = rise(f, 2, fps);
  const art = (i: number, lf: number) =>
    i === 0 ? <KeysArt f={lf} /> : i === 1 ? <SnapArt f={lf} fps={fps} /> : <MenuArt f={lf} />;

  return (
    <AbsoluteFill>
      <div
        style={{
          position: 'absolute',
          left: (portrait ? 72 : 110) * u,
          top: (portrait ? 96 : 140) * u,
          fontFamily: F.serif,
          fontWeight: 500,
          fontSize: (portrait ? 84 : 78) * u,
          letterSpacing: -1.8 * u,
          color: C.ink,
          opacity: head,
          transform: `translateY(${(1 - head) * 16 * u}px)`,
        }}
      >
        Small, and <span style={{fontStyle: 'italic'}}>yours to tune.</span>
      </div>
      {CARDS.map((card, i) => {
        const delay = 8 + i * 9;
        const a = rise(f, delay, fps);
        const lf = f - delay;
        const box: React.CSSProperties = portrait
          ? {left: 72 * u, top: (262 + i * 348) * u, width: 936 * u, height: 316 * u}
          : {left: (110 + i * 580) * u, top: 296 * u, width: 540 * u, height: 596 * u};
        return (
          <div
            key={card.title}
            style={{
              position: 'absolute',
              ...box,
              boxSizing: 'border-box',
              background: C.sheet,
              border: `${2.5 * u}px solid ${C.ink}`,
              borderRadius: 26 * u,
              boxShadow: `0 ${14 * u}px ${30 * u}px rgba(58,42,16,0.10)`,
              opacity: a,
              transform: `translateY(${(1 - a) * 36 * u}px)`,
              display: 'flex',
              flexDirection: portrait ? 'row' : 'column',
              alignItems: portrait ? 'center' : 'stretch',
              padding: (portrait ? 30 : 40) * u,
              gap: (portrait ? 34 : 26) * u,
            }}
          >
            <div
              style={{
                width: (portrait ? 400 : 460) * u,
                height: (portrait ? 222 : 256) * u,
                flexShrink: 0,
                background: C.paperMid,
                borderRadius: 16 * u,
              }}
            >
              {art(i, lf)}
            </div>
            <div>
              <div
                style={{
                  fontFamily: F.serif,
                  fontWeight: 500,
                  fontSize: (portrait ? 56 : 58) * u,
                  letterSpacing: -1 * u,
                  lineHeight: 1.08,
                  color: C.ink,
                }}
              >
                {card.title}
              </div>
              <div
                style={{
                  fontFamily: F.sans,
                  fontWeight: 400,
                  fontSize: (portrait ? 29 : 30) * u,
                  lineHeight: 1.38,
                  color: C.inkSoft,
                  marginTop: 14 * u,
                }}
              >
                {card.body}
              </div>
            </div>
          </div>
        );
      })}
    </AbsoluteFill>
  );
};
