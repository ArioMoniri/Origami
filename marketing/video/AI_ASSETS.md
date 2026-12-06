# AI-generated assets

Two files in `public/ai/` were generated with [Higgsfield](https://higgsfield.ai)
on 6 December 2026. Everything else in this project (the icon animation, the
gesture diagrams, the feature cards, the end card) is drawn in code.

Where they are used: the first two seconds of `docs/media/launch.mp4` play the
clip below before it dissolves into the drawn icon. Nothing AI-generated appears
in `hero.mp4`, `hero.gif`, `social.mp4`, the banner, the social preview or the
marketing stills.

| File | Kind | Model | Cost |
|---|---|---|---|
| `public/ai/paper-fox-hero.jpg` | Still, 2688 × 1520 | GPT Image 2.6 (`gpt_image_2_6`), quality high, 2k, 16:9 | 2 credits |
| `public/ai/paper-fox-fold.mp4` | Image-to-video, 1920 × 1080, 25 fps, first 3 s of a 5 s clip | MAGI-2 (`magi_2`), 1080p, no audio | 12.5 credits |

One generation each; neither was regenerated. Both were checked for garbled
shapes, text and logos before being kept. The clip was trimmed to its first
three seconds because the fold covers the fox's face after that.

## Still

Reference image: `design/app-icon.svg` rendered to a 1024 × 1024 PNG, passed as
an image reference for the fox's silhouette.

Prompt:

> Editorial still-life photograph, 50mm lens at f/2.8, shot from a three-quarter
> angle slightly above. On a pale oak desk, a single sheet of warm cream paper is
> half-folded into an origami fox head: the two pointed ears and the angular
> faceted face are already formed with crisp creases, while the lower part of the
> sheet is still flat and unfolded on the desk, showing faint diagonal crease
> lines. The fox shape follows the silhouette in the reference image (pointed
> ears, tapered chin, geometric facets), but made of real matte cream paper with
> visible paper fibre, not black. To the right, slightly out of focus, the lower
> corner of an open silver aluminium laptop with its large glass trackpad
> visible. Soft diffuse north-window daylight from the left, gentle natural
> shadows, shallow depth of field, muted warm neutral palette of cream, oak and
> soft grey. Calm, quiet, precise. No text, no letters, no logos, no keyboard
> legends in focus, no hands, no people, no extra objects.

## Clip

Start frame: the still above.

Prompt:

> Locked-off macro product shot with a very slow, barely perceptible push-in. The
> cream paper sheet folds itself, with no hands: the two front corners of the
> flat sheet lift slowly off the oak desk and fold neatly inward along their
> existing crease lines, tucking under the origami fox head, one after the other,
> with the stiff, precise motion of real paper. The fox head stays rigid and
> keeps its exact shape, ears and facets unchanged. Soft daylight from the window
> stays constant, shadows move naturally with the folding paper. The laptop and
> desk stay completely still. Realistic stop-motion-free smooth motion, shallow
> depth of field, calm and quiet. No hands, no people, no text, no logos, no new
> objects, no morphing, no camera shake.
