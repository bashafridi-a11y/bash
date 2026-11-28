# patty she — music video

Story music video for **"patty she"**, a Pashto ghazal by Khatir Afridi (track by bashafridi).

- `patty_she_animated.mp4` — the finished video (1080p, 3:27, compressed for GitHub)
- `scenes/` — cover art plus the four OpenArt scene images, one per couplet (free-plan watermark)
- `clips/` — HeyGen animations of scenes 1, 3 and 4 (free-plan watermark)
- `lyrics/` — Pashto lines (`p*.txt`), English lines (`e*.txt`) and title cards
- `story.sh` — builds the story video with ffmpeg
- `render.sh` — builds the simple cover-art visualizer version

## Rebuild

Run from this folder, with the song file:

```bash
./story.sh path/to/patty_she.mp3 patty_she_animated.mp4
```

Scene start times (in seconds) are in `SEGS` and `STARTS` in `story.sh`. If a file `clips/a<N>.mp4` exists, scene N uses that animation (looped forward and back) instead of the still image.

## To do

- Animate scene 2 (mountain path) once the HeyGen allowance resets.
- Check the English meanings and scene timings.
