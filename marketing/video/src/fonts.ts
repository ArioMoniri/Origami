import {loadFont} from '@remotion/fonts';
import {staticFile} from 'remotion';

const faces: Array<[string, string, string, 'normal' | 'italic']> = [
  ['Inter', 'fonts/Inter-Regular.otf', '400', 'normal'],
  ['Inter', 'fonts/Inter-Medium.otf', '500', 'normal'],
  ['Inter', 'fonts/Inter-SemiBold.otf', '600', 'normal'],
  ['JetBrains Mono', 'fonts/JetBrainsMono-Medium.ttf', '500', 'normal'],
  ['Newsreader', 'fonts/newsreader-latin-400-normal.woff2', '400', 'normal'],
  ['Newsreader', 'fonts/newsreader-latin-400-italic.woff2', '400', 'italic'],
  ['Newsreader', 'fonts/newsreader-latin-500-normal.woff2', '500', 'normal'],
  ['Newsreader', 'fonts/newsreader-latin-500-italic.woff2', '500', 'italic'],
];

let started = false;

// loadFont() holds the render (delayRender) until each face is ready.
export const ensureFonts = () => {
  if (started) return;
  started = true;
  for (const [family, file, weight, style] of faces) {
    void loadFont({family, url: staticFile(file), weight, style});
  }
};
