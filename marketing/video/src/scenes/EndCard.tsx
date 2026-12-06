import React from 'react';
import {AbsoluteFill, useCurrentFrame, useVideoConfig} from 'remotion';
import {C, F} from '../theme';
import {TileFace} from '../components/Fox';
import {rise} from './common';

export const EndCard: React.FC = () => {
  const f = useCurrentFrame();
  const {width, height, fps} = useVideoConfig();
  const portrait = height > width;
  const u = portrait ? width / 1080 : width / 1920;
  const a = rise(f, 4, fps);
  const b = rise(f, 12, fps);
  const c = rise(f, 20, fps);
  const size = 210 * u;
  return (
    <AbsoluteFill style={{alignItems: 'center', justifyContent: 'center', flexDirection: 'column'}}>
      <div
        style={{
          opacity: a,
          transform: `translateY(${(1 - a) * 20 * u}px)`,
          filter: `drop-shadow(0 ${8 * u}px ${14 * u}px rgba(58,42,16,0.24))`,
        }}
      >
        <TileFace size={size} id="end" />
      </div>
      <div
        style={{
          fontFamily: F.serif,
          fontWeight: 500,
          fontSize: 112 * u,
          letterSpacing: -2.6 * u,
          color: C.ink,
          marginTop: 26 * u,
          lineHeight: 1.05,
          opacity: a,
        }}
      >
        Origami
      </div>
      <div
        style={{
          fontFamily: F.serif,
          fontStyle: 'italic',
          fontSize: 52 * u,
          color: C.ink,
          marginTop: 16 * u,
          opacity: b,
          transform: `translateY(${(1 - b) * 14 * u}px)`,
        }}
      >
        Free and open source
      </div>
      <div
        style={{
          fontFamily: F.mono,
          fontWeight: 500,
          fontSize: (portrait ? 40 : 38) * u,
          color: C.ink,
          marginTop: 44 * u,
          padding: `${16 * u}px ${30 * u}px`,
          border: `${2.5 * u}px solid ${C.ink}`,
          borderRadius: 16 * u,
          background: C.sheet,
          opacity: c,
          transform: `translateY(${(1 - c) * 14 * u}px)`,
        }}
      >
        github.com/ArioMoniri/Origami
      </div>
      <div
        style={{
          fontFamily: F.sans,
          fontWeight: 500,
          fontSize: 27 * u,
          color: C.inkSoft,
          marginTop: 30 * u,
          opacity: c,
        }}
      >
        macOS 13 or later · Apple silicon and Intel · GPL-3.0
      </div>
    </AbsoluteFill>
  );
};
