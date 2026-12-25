# Parasocial Effervescence: how to continue

An album written in code by Claude and directed by Alisher. Read README.md (rules), COMPASS.md (taste), and the opening comment of each .csd before you change or add anything.

You did not live through the first session. These notes and the code are what is left of it. Do not pretend to remember more. Listen to Alisher's ears before you trust these notes.

## Who does what

- Claude chooses ideas, writes the code, measures, and says what it cannot judge. It cannot hear.
- Alisher directs: he listens, cuts, and decides. He does not read code. Explain the sound, not the syntax.
- Write to him in Simplified Technical English: short sentences, one term for each thing. Put decisions he must make under their own heading, at the end. Public texts (README, programme) keep a natural tone.
- Give an honest opinion. Say when something is weak, late, clipped or wrong.
- Send a sound early, change one thing at a time, and say which words you interpreted ("the middle" was midrange).
- No generative music services. Everything is code that runs here.

## What his cuts taught

- Track 01: grass, coloured backdrop, connecting lines, progress graph, section names and feeling words were all removed. Each removal made it stronger. The drum became a pulse of the whole swarm.
- Track 02: microtones were moved to one scale, the kick was removed, hard attacks were softened, the formula became a rotating spiral that is never cut off.
- Track 03: binaural pulse, triplets that restart on the square numbers (bars 1, 4, 9, 16...), straight kick, deep ducking, changes only every 7 bars.
- Before a listener has heard a piece, tell him where spoilers begin.

## The state of things

| | music | light | programme | poem | film |
|---|---|---|---|---|---|
| 01 Nobody Conducts | done | done | done | done | done (not in git, 210 MB) |
| 02 One Key | done | done | done | done | to do |
| 03 When or What | done, ask if final | first version, waiting for his notes | to do | to do | to do |

The poem page of track 03 can be copied from track 02: change the title, the file name and the colours.

`index.html` in the root is the front page of the album. It has one quiet block for each track and no script. It had small live previews, and Alisher removed them. When you add a track, add its block.

## Next steps, agreed

1. He listens to the masters on good monitors, and may compare track 01 with his own Ozone master.
2. Publish on GitHub as `parasocial-effervescence`, code MIT, music and films CC BY-SA 4.0. Ask before anything becomes public. WAV and MP4 go to Releases.
3. Website at `effervescence.alisher.xyz` from the same repo. The front page is ready.
4. A last card for the film of track 01: "If you prefer reading", with a QR code to the website. Test the QR code against the live address first.

## How to build

- Needs: Csound 6.18, ffmpeg, Python 3, Node. For page pictures and films also Playwright with Chromium, numpy and scipy.
- `./render.sh 01-nobody-conducts` plays the code into a WAV, a 24-bit master and an MP3.
- Pages: `python3 -m http.server` in the track folder. The poem does not load from a plain file.
- `01-nobody-conducts/film/` shows how a page becomes a vertical film: the clock is stepped by hand. In that film the picture is zoomed so that a fifth of the width is cropped on each side.
- Studies, older sketches, measuring scripts and one unfinished draft are not in this repo. Alisher has them in the handoff package.

## Each page is a second performance

The light never reads the sound. The page solves the same equation again. After any change to the music, compare the events of the page with the events of Csound. They matched within about 1 ms.
The start screen states the number of lines of code. Count again after every change.

## Traps we fell into

- Csound: `-(x) ^ 2` is positive. Write `0 - x * x`.
- Csound: `dcblock2` with its default setting removes much of the bass.
- Csound: two assignments in one line fail when an expression begins with a minus. A variable whose name starts with `b` is a boolean.
- Csound: a comparison inside an array index does not parse. Use a variable.
- A bell-shaped note is late by the time it needs to rise. Start it earlier.
- A canvas fades to a grey stain, because it has 256 levels. Use floating point for slow light.
- JavaScript: `-(x ** 2)` needs the brackets.
