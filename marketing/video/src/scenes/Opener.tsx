import React from 'react';
import {AbsoluteFill, OffthreadVideo, staticFile, useCurrentFrame, useVideoConfig} from 'remotion';
import {C, F} from '../theme';
import {IconUnfold, UNFOLD_FRAMES} from '../components/Fox';
import {ramp, rise} from './common';

export const AI_CLIP_FRAMES = 66;

/**
 * Optional cold open: the generated clip of a paper sheet folding itself
 * (see AI_ASSETS.md). It dissolves into the vector sheet that becomes the icon.
 */
export const PaperClip: React.FC = () => {
  const f = useCurrentFrame();
  const fade = 1 - ramp(f, AI_CLIP_FRAMES - 16, AI_CLIP_FRAMES);
  const scale = 1.02 + 0.03 * (f / AI_CLIP_FRAMES);
  return (
    <AbsoluteFill style={{opacity: Math.min(1, fade), backgroundColor: C.paper}}>
      <OffthreadVideo
        src={staticFile('ai/paper-fox-fold.mp4')}
        muted
        style={{width: '100%', height: '100%', objectFit: 'cover', transform: `scale(${scale})`}}
      />
    </AbsoluteFill>
  );
};

/** The sheet unfolds into the icon, then the name and the one-line pitch. */
export const Opener: React.FC<{pace?: number}> = ({pace = 1}) => {
  const f = useCurrentFrame() * pace;
  const {width, height, fps} = useVideoConfig();
  const portrait = height > width;
  const u = portrait ? width / 1080 : width / 1920;
  const size = (portrait ? 330 : 300) * u;

  const settle = rise(f, UNFOLD_FRAMES - 16, fps);
  const name = rise(f, UNFOLD_FRAMES - 8, fps);
  const pitch = rise(f, UNFOLD_FRAMES + 4, fps);
  const sub = rise(f, UNFOLD_FRAMES + 16, fps);
  const lift = (portrait ? 250 : 190) * u * settle;

  return (
    <AbsoluteFill>
      <div
        style={{
          position: 'absolute',
          left: width / 2 - size / 2,
          top: height / 2 - size / 2 - lift,
        }}
      >
        <IconUnfold frame={f} size={size} />
      </div>
      <div
        style={{
          position: 'absolute',
          left: 0,
          right: 0,
          top: height / 2 - lift + size / 2 + 34 * u,
          textAlign: 'center',
        }}
      >
        <div
          style={{
            fontFamily: F.serif,
            fontWeight: 500,
            fontSize: (portrait ? 150 : 138) * u,
            letterSpacing: -3.5 * u,
            lineHeight: 1.05,
            color: C.ink,
            opacity: name,
            transform: `translateY(${(1 - name) * 22 * u}px)`,
          }}
        >
          Origami
        </div>
        <div
          style={{
            fontFamily: F.serif,
            fontWeight: 400,
            fontSize: (portrait ? 58 : 54) * u,
            lineHeight: 1.2,
            letterSpacing: -0.6 * u,
            color: C.ink,
            marginTop: 20 * u,
            opacity: pitch,
            transform: `translateY(${(1 - pitch) * 18 * u}px)`,
          }}
        >
          {portrait ? (
            <>
              Move and resize any Mac window
              <br />
              <span style={{fontStyle: 'italic'}}>from the trackpad.</span>
            </>
          ) : (
            <>
              Move and resize any Mac window{' '}
              <span style={{fontStyle: 'italic'}}>from the trackpad.</span>
            </>
          )}
        </div>
        <div
          style={{
            fontFamily: F.sans,
            fontWeight: 500,
            fontSize: (portrait ? 34 : 30) * u,
            color: C.inkSoft,
            marginTop: 26 * u,
            opacity: sub,
          }}
        >
          Hold two keys, then drag or pinch.
        </div>
      </div>
    </AbsoluteFill>
  );
};
