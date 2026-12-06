import React from 'react';
import {AbsoluteFill, Easing, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

const clamp = {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'} as const;

export const ramp = (f: number, a: number, b: number, easing = Easing.bezier(0.45, 0, 0.2, 1)) =>
  interpolate(f, [a, b], [0, 1], {...clamp, easing});

export const rise = (f: number, delay: number, fps: number) =>
  spring({frame: f - delay, fps, config: {damping: 200, stiffness: 120, mass: 0.9}});

/** Fades a scene's content in and out over the shared paper ground. */
export const Scene: React.FC<{
  duration: number;
  fadeIn?: number;
  fadeOut?: number;
  children: React.ReactNode;
}> = ({duration, fadeIn = 12, fadeOut = 12, children}) => {
  const f = useCurrentFrame();
  const a = fadeIn ? ramp(f, 0, fadeIn) : 1;
  const b = fadeOut ? 1 - ramp(f, duration - fadeOut, duration) : 1;
  return <AbsoluteFill style={{opacity: Math.min(a, b)}}>{children}</AbsoluteFill>;
};

export const useScale = () => {
  const {width, height} = useVideoConfig();
  return {width, height, portrait: height > width, fps: useVideoConfig().fps};
};
