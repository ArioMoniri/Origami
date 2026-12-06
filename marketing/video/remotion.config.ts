import {Config} from '@remotion/cli/config';

Config.setVideoImageFormat('jpeg');
Config.setJpegQuality(95);
Config.setCodec('h264');
Config.setPixelFormat('yuv420p');
Config.setOverwriteOutput(true);

// Point Remotion at a browser that is already installed when it cannot
// download its own (CI, sandboxes): ORIGAMI_CHROME=/path/to/chrome-headless-shell
if (process.env.ORIGAMI_CHROME) {
  Config.setBrowserExecutable(process.env.ORIGAMI_CHROME);
}
