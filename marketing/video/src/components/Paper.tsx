import React from 'react';
import {AbsoluteFill, useVideoConfig} from 'remotion';
import {C} from '../theme';

/**
 * The folded-paper ground used behind every scene: a warm sheet that has been
 * folded and opened again, like the app icon and the DMG background.
 */
export const Paper: React.FC<{creases?: boolean; children?: React.ReactNode}> = ({
  creases = true,
  children,
}) => {
  const {width: w, height: h} = useVideoConfig();
  const cx = w / 2;
  const cy = h / 2;
  return (
    <AbsoluteFill style={{backgroundColor: C.paper}}>
      <svg width={w} height={h} style={{position: 'absolute', inset: 0}}>
        <defs>
          <linearGradient id="paper-ground" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0" stopColor={C.paper} />
            <stop offset="1" stopColor={C.paperMid} />
          </linearGradient>
        </defs>
        <rect width={w} height={h} fill="url(#paper-ground)" />
        {creases ? (
          <g>
            {/* two facets catch the light differently */}
            <path d={`M0 0 L${cx} ${cy} L0 ${h} Z`} fill="#fff" opacity={0.35} />
            <path d={`M${w} 0 L${cx} ${cy} L${w} ${h} Z`} fill="#8a7a5c" opacity={0.035} />
            <g stroke={C.crease} strokeWidth={Math.max(1, w / 1280)} fill="none">
              <path d={`M0 0 L${w} ${h} M${w} 0 L0 ${h}`} opacity={0.5} />
              <path d={`M${cx} 0 V${h}`} opacity={0.32} />
            </g>
          </g>
        ) : null}
      </svg>
      {children}
    </AbsoluteFill>
  );
};
