import React from 'react';
import {AbsoluteFill, Composition, Sequence, useCurrentFrame, useVideoConfig} from 'remotion';
import {ensureFonts} from './fonts';
import {FPS} from './theme';
import {Paper} from './components/Paper';
import {GestureScene, LANDSCAPE, PORTRAIT} from './components/GestureScene';
import {Display} from './components/Stage';
import {
  LAUNCH_GESTURE_FRAMES,
  LAUNCH_RESIZE_AT,
  LOOP_FRAMES,
  launchTimeline,
  loopTimeline,
  seg,
} from './gesture';
import {Scene} from './scenes/common';
import {AI_CLIP_FRAMES, Opener, PaperClip} from './scenes/Opener';
import {Features} from './scenes/Features';
import {Footage} from './scenes/Footage';
import {EndCard} from './scenes/EndCard';

ensureFonts();

/* README hero: the move and resize beats as one seamless loop. */
const ReadmeHero: React.FC = () => {
  const f = useCurrentFrame();
  const {width} = useVideoConfig();
  return (
    <Paper>
      <GestureScene
        layout={{...LANDSCAPE, s: width / 1920}}
        state={loopTimeline(f % LOOP_FRAMES)}
        variant="both"
      />
    </Paper>
  );
};

const LaunchGesture: React.FC = () => {
  const f = useCurrentFrame();
  return (
    <GestureScene
      layout={LANDSCAPE}
      state={launchTimeline(f)}
      variant="single"
      beat={seg(f, LAUNCH_RESIZE_AT - 8, LAUNCH_RESIZE_AT + 8)}
      oneEdge={seg(f, 212, 224)}
    />
  );
};

// Scenes hand over through the bare paper: one fades out, then the next fades in.
const X = 0;

const LAUNCH = (() => {
  const opener = {from: AI_CLIP_FRAMES - 14, dur: 170};
  const gesture = {from: opener.from + opener.dur - X, dur: LAUNCH_GESTURE_FRAMES};
  const features = {from: gesture.from + gesture.dur - X, dur: 124};
  const footage = {from: features.from + features.dur - X, dur: 116};
  const end = {from: footage.from + footage.dur - X, dur: 100};
  return {opener, gesture, features, footage, end, total: end.from + end.dur};
})();

const Launch: React.FC = () => (
  <Paper>
    <Sequence from={LAUNCH.opener.from} durationInFrames={LAUNCH.opener.dur}>
      <Scene duration={LAUNCH.opener.dur} fadeIn={0}>
        <Opener />
      </Scene>
    </Sequence>
    <Sequence durationInFrames={AI_CLIP_FRAMES}>
      <PaperClip />
    </Sequence>
    <Sequence from={LAUNCH.gesture.from} durationInFrames={LAUNCH.gesture.dur}>
      <Scene duration={LAUNCH.gesture.dur}>
        <LaunchGesture />
      </Scene>
    </Sequence>
    <Sequence from={LAUNCH.features.from} durationInFrames={LAUNCH.features.dur}>
      <Scene duration={LAUNCH.features.dur}>
        <Features />
      </Scene>
    </Sequence>
    <Sequence from={LAUNCH.footage.from} durationInFrames={LAUNCH.footage.dur}>
      <Scene duration={LAUNCH.footage.dur}>
        <Footage />
      </Scene>
    </Sequence>
    <Sequence from={LAUNCH.end.from} durationInFrames={LAUNCH.end.dur}>
      <Scene duration={LAUNCH.end.dur} fadeOut={0}>
        <EndCard />
      </Scene>
    </Sequence>
  </Paper>
);

const SOCIAL_PACE = 1.2;

const SOCIAL = (() => {
  const opener = {from: 0, dur: 122};
  const gesture = {from: opener.from + opener.dur - X, dur: Math.round(LOOP_FRAMES / SOCIAL_PACE) - 4};
  const features = {from: gesture.from + gesture.dur - X, dur: 76};
  const end = {from: features.from + features.dur - X, dur: 54};
  return {opener, gesture, features, end, total: end.from + end.dur};
})();

const SocialGesture: React.FC = () => {
  const f = useCurrentFrame();
  return <GestureScene layout={PORTRAIT} state={loopTimeline(f * SOCIAL_PACE)} variant="both" />;
};

const Social: React.FC = () => (
  <Paper>
    <Sequence from={SOCIAL.opener.from} durationInFrames={SOCIAL.opener.dur}>
      <Scene duration={SOCIAL.opener.dur} fadeIn={0}>
        <Opener pace={1.35} />
      </Scene>
    </Sequence>
    <Sequence from={SOCIAL.gesture.from} durationInFrames={SOCIAL.gesture.dur}>
      <Scene duration={SOCIAL.gesture.dur}>
        <SocialGesture />
      </Scene>
    </Sequence>
    <Sequence from={SOCIAL.features.from} durationInFrames={SOCIAL.features.dur}>
      <Scene duration={SOCIAL.features.dur}>
        <Features pace={1.5} />
      </Scene>
    </Sequence>
    <Sequence from={SOCIAL.end.from} durationInFrames={SOCIAL.end.dur}>
      <Scene duration={SOCIAL.end.dur} fadeOut={0}>
        <EndCard />
      </Scene>
    </Sequence>
  </Paper>
);

/* Stills for marketing/screenshots: stand-in desktops, the diagram and the paper ground. */
type StillProps = {frame: number; timeline: 'loop' | 'launch'};
const stateFor = ({frame, timeline}: StillProps) =>
  timeline === 'launch' ? launchTimeline(frame) : loopTimeline(frame);

const DesktopStill: React.FC<StillProps> = (props) => {
  const {width} = useVideoConfig();
  return (
    <AbsoluteFill>
      <Display x={0} y={0} width={width} state={stateFor(props)} bare />
    </AbsoluteFill>
  );
};

const DiagramStill: React.FC<StillProps> = (props) => {
  const {width} = useVideoConfig();
  const pad = width * 0.02;
  return (
    <AbsoluteFill>
      <Display x={pad} y={pad} width={width - pad * 2} state={stateFor(props)} />
    </AbsoluteFill>
  );
};

const Ground: React.FC = () => <Paper />;

export const Root: React.FC = () => (
  <>
    <Composition id="Launch" component={Launch} width={1920} height={1080} fps={FPS} durationInFrames={LAUNCH.total} />
    <Composition id="ReadmeHero" component={ReadmeHero} width={1280} height={720} fps={FPS} durationInFrames={LOOP_FRAMES} />
    <Composition id="Social" component={Social} width={1080} height={1350} fps={FPS} durationInFrames={SOCIAL.total} />
    <Composition id="DesktopStill" component={DesktopStill} width={2560} height={1600} fps={FPS} durationInFrames={1} defaultProps={{frame: 150, timeline: 'loop' as const}} />
    <Composition id="DiagramStill" component={DiagramStill} width={2000} height={1300} fps={FPS} durationInFrames={1} defaultProps={{frame: 150, timeline: 'loop' as const}} />
    <Composition id="Ground" component={Ground} width={2880} height={1800} fps={FPS} durationInFrames={1} />
    <Composition id="GroundWide" component={Ground} width={3840} height={1646} fps={FPS} durationInFrames={1} />
  </>
);
