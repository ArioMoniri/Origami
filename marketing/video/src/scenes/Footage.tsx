import React from 'react';
import {AbsoluteFill, Img, OffthreadVideo, staticFile, useCurrentFrame, useVideoConfig} from 'remotion';
import manifestJson from '../../public/captures/manifest.json';
import {C, F} from '../theme';
import {Display} from '../components/Stage';
import {LOOP_FRAMES, loopTimeline} from '../gesture';
import {rise} from './common';

type Capture = {file: string; width: number; height: number};
type Manifest = {
  video: (Capture & {seconds: number}) | null;
  images: Capture[];
};

export const captures = manifestJson as Manifest;
export const hasCaptures = Boolean(captures.video) || captures.images.length > 0;

const fit = (c: {width: number; height: number}, maxW: number, maxH: number) => {
  const k = Math.min(maxW / c.width, maxH / c.height);
  return {width: c.width * k, height: c.height * k};
};

const Frame: React.FC<{
  width: number;
  height: number;
  u: number;
  children: React.ReactNode;
  style?: React.CSSProperties;
}> = ({width, height, u, children, style}) => (
  <div
    style={{
      width,
      height,
      borderRadius: 18 * u,
      overflow: 'hidden',
      border: `${2.5 * u}px solid ${C.ink}`,
      boxShadow: `0 ${18 * u}px ${40 * u}px rgba(58,42,16,0.18)`,
      background: C.sheet,
      boxSizing: 'content-box',
      ...style,
    }}
  >
    {children}
  </div>
);

/**
 * Real app footage when it has been synced into public/captures/ (see
 * scripts/sync-captures.mjs); otherwise a drawn stand-in desktop.
 */
export const Footage: React.FC = () => {
  const f = useCurrentFrame();
  const {width, height, fps, durationInFrames} = useVideoConfig();
  const u = width / 1920;
  const head = rise(f, 2, fps);
  const body = rise(f, 8, fps);
  const top = 236 * u;
  const maxW = width - 300 * u;
  const maxH = height - top - 96 * u;

  // Play the whole capture within the scene, never slower than real time.
  const videoRate = captures.video
    ? Math.max(1, (captures.video.seconds * fps) / (durationInFrames - 6))
    : 1;

  let content: React.ReactNode;
  if (captures.video) {
    const size = fit(captures.video, maxW, maxH);
    content = (
      <Frame {...size} u={u}>
        <OffthreadVideo
          muted
          playbackRate={videoRate}
          src={staticFile(`captures/${captures.video.file}`)}
          style={{width: '100%', height: '100%', objectFit: 'cover'}}
        />
      </Frame>
    );
  } else if (captures.images.length) {
    const shown = captures.images.slice(0, 3);
    const gap = 44 * u;
    const colW = (maxW - gap * (shown.length - 1)) / shown.length;
    content = (
      <div style={{display: 'flex', gap, alignItems: 'center'}}>
        {shown.map((c, i) => {
          const a = rise(f, 8 + i * 8, fps);
          return (
            <Frame
              key={c.file}
              {...fit(c, colW, maxH)}
              u={u}
              style={{opacity: a, transform: `translateY(${(1 - a) * 30 * u}px)`}}
            >
              <Img src={staticFile(`captures/${c.file}`)} style={{width: '100%', height: '100%'}} />
            </Frame>
          );
        })}
      </div>
    );
  } else {
    const w = Math.min(maxW, (maxH * 1000) / 625);
    content = (
      <div style={{position: 'relative', width: w, height: (w * 625) / 1000}}>
        <Display x={0} y={0} width={w} state={loopTimeline((f * 1.9 + 20) % LOOP_FRAMES)} />
      </div>
    );
  }

  return (
    <AbsoluteFill>
      <div
        style={{
          position: 'absolute',
          left: 0,
          right: 0,
          top: 96 * u,
          textAlign: 'center',
          fontFamily: F.serif,
          fontWeight: 500,
          fontSize: 78 * u,
          letterSpacing: -1.8 * u,
          color: C.ink,
          opacity: head,
        }}
      >
        Lives in the menu bar. <span style={{fontStyle: 'italic'}}>Stays out of the Dock.</span>
      </div>
      <div
        style={{
          position: 'absolute',
          left: 0,
          right: 0,
          top,
          height: maxH,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          opacity: body,
          transform: `translateY(${(1 - body) * 24 * u}px)`,
        }}
      >
        {content}
      </div>
    </AbsoluteFill>
  );
};
