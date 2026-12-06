import React from 'react';
import {C, F} from '../theme';
import {GestureState, readout} from '../gesture';
import {Display, KeyCap, Trackpad} from './Stage';

export type StageLayout = {
  s: number; // scale applied to every number below
  display: {x: number; y: number; w: number};
  text: {x: number; y: number; w: number};
  pad: {x: number; y: number; w: number};
  keys: {x: number; y: number; size: number; direction: 'row' | 'column'};
};

export const LANDSCAPE: StageLayout = {
  s: 1,
  display: {x: 104, y: 196, w: 1100},
  text: {x: 1296, y: 176, w: 540},
  pad: {x: 1296, y: 622, w: 392},
  keys: {x: 1724, y: 622, size: 104, direction: 'column'},
};

export const PORTRAIT: StageLayout = {
  s: 1,
  display: {x: 60, y: 318, w: 960},
  text: {x: 72, y: 96, w: 940},
  pad: {x: 72, y: 1002, w: 450},
  keys: {x: 590, y: 1086, size: 168, direction: 'row'},
};

const Step: React.FC<{
  s: number;
  title: string;
  sub: string;
  active: number;
}> = ({s, title, sub, active}) => (
  <div style={{opacity: 0.26 + 0.74 * active, display: 'flex', alignItems: 'flex-start', gap: 22 * s}}>
    <div
      style={{
        width: 14 * s,
        height: 14 * s,
        borderRadius: 7 * s,
        marginTop: 42 * s,
        background: C.seal,
        opacity: active,
        flexShrink: 0,
      }}
    />
    <div>
      <div style={{fontFamily: F.serif, fontWeight: 500, fontSize: 92 * s, lineHeight: 1, letterSpacing: -1.5 * s, color: C.ink}}>
        {title}
      </div>
      <div style={{fontFamily: F.sans, fontWeight: 500, fontSize: 36 * s, lineHeight: 1.25, marginTop: 10 * s, color: C.inkSoft}}>
        {sub}
      </div>
    </div>
  </div>
);

const Beat: React.FC<{
  s: number;
  show: number;
  index: string;
  title: string;
  body: React.ReactNode;
  children?: React.ReactNode;
}> = ({s, show, index, title, body, children}) => (
  <div
    style={{
      position: 'absolute',
      left: 0,
      top: 0,
      right: 0,
      opacity: show,
      transform: `translateY(${(1 - show) * 18 * s}px)`,
    }}
  >
    <div style={{fontFamily: F.mono, fontWeight: 500, fontSize: 26 * s, letterSpacing: 2 * s, color: C.seal}}>
      {index}
    </div>
    <div
      style={{
        fontFamily: F.serif,
        fontWeight: 500,
        fontSize: 132 * s,
        lineHeight: 1.02,
        letterSpacing: -3 * s,
        color: C.ink,
        marginTop: 6 * s,
      }}
    >
      {title}
    </div>
    <div style={{fontFamily: F.sans, fontWeight: 400, fontSize: 33 * s, lineHeight: 1.36, color: C.inkSoft, marginTop: 14 * s}}>
      {body}
    </div>
    {children}
  </div>
);

/**
 * The explanatory diagram: display, trackpad and key caps driven by a gesture
 * state, with either both steps listed (README loop) or one beat at a time.
 */
export const GestureScene: React.FC<{
  layout: StageLayout;
  state: GestureState;
  variant: 'both' | 'single';
  /** 0 = the move beat, 1 = the resize beat (single variant). */
  beat?: number;
  /** 0..1, switches the resize copy to the one-edge note. */
  oneEdge?: number;
}> = ({layout, state, variant, beat = 0, oneEdge = 0}) => {
  const {s, display, text, pad, keys} = layout;
  const k = (n: number) => n * s;
  const resizing = state.resize;
  const moving = Math.max(state.move, 0);
  return (
    <>
      <Display x={k(display.x)} y={k(display.y)} width={k(display.w)} state={state} />

      <div style={{position: 'absolute', left: k(text.x), top: k(text.y), width: k(text.w)}}>
        {variant === 'both' ? (
          <div
            style={{
              display: 'flex',
              flexDirection: keys.direction === 'row' ? 'row' : 'column',
              gap: k(keys.direction === 'row' ? 70 : 34),
            }}
          >
            <Step s={s} title="Move" sub="drag one finger" active={moving} />
            <Step s={s} title="Resize" sub="pinch two fingers" active={resizing} />
          </div>
        ) : (
          <>
            <Beat
              s={s}
              show={1 - beat}
              index="01"
              title="Move"
              body={<>Drag one finger. The window under the pointer follows. No title bar to aim for.</>}
            />
            <Beat
              s={s}
              show={beat}
              index="02"
              title="Resize"
              body={
                <div style={{position: 'relative', height: k(92)}}>
                  <div style={{position: 'absolute', inset: 0, opacity: 1 - oneEdge}}>
                    Spread or pinch two fingers. All four edges follow them.
                  </div>
                  <div style={{position: 'absolute', inset: 0, opacity: oneEdge}}>
                    Rest one finger and only the other side moves.
                  </div>
                </div>
              }
            >
              <div
                style={{
                  fontFamily: F.mono,
                  fontWeight: 500,
                  fontSize: k(58),
                  color: C.ink,
                  marginTop: k(14),
                  letterSpacing: k(-1),
                  whiteSpace: 'nowrap',
                }}
              >
                {readout(state.win)}
                <span style={{fontFamily: F.sans, fontSize: k(26), color: C.inkFaint, marginLeft: k(14), letterSpacing: 0}}>
                  pt
                </span>
              </div>
            </Beat>
          </>
        )}
      </div>

      <Trackpad x={k(pad.x)} y={k(pad.y)} width={k(pad.w)} state={state} />

      <div
        style={{
          position: 'absolute',
          left: k(keys.x),
          top: k(keys.y),
          display: 'flex',
          flexDirection: keys.direction,
          gap: k(keys.size * 0.14),
        }}
      >
        <KeyCap glyph="option" size={k(keys.size)} pressed={state.keys} />
        <KeyCap glyph="command" size={k(keys.size)} pressed={state.keys} />
      </div>
      <div
        style={{
          position: 'absolute',
          left: k(keys.direction === 'column' ? pad.x : keys.x),
          top: k(keys.direction === 'column' ? pad.y - 50 : keys.y - 58),
          fontFamily: F.sans,
          fontWeight: 500,
          fontSize: k(keys.direction === 'column' ? 27 : 34),
          color: C.inkSoft,
          whiteSpace: 'nowrap',
        }}
      >
        {keys.direction === 'column' ? 'Hold both keys, then touch the trackpad' : 'Hold both keys'}
      </div>
    </>
  );
};
