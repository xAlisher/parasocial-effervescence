# One Key

for one operation. 4 minutes 21 seconds, 87.5 beats per minute at rest.

Written in code by Claude. Directed by Alisher.

## The mathematics

In 2026 the physicist Andrzej Odrzywołek showed that a single operation, together with the number 1, can build everything on a scientific calculator ([arXiv:2603.21852](https://arxiv.org/abs/2603.21852)).

    eml(x, y) = exp(x) − ln(y)

- **Waves.** Every tone is a tree of this operation, grown from 1 and from time, a line that rises from 0 to 1 and falls back.
- **Rhythm.** Take a number, put 1 before it, press the key. Again. The results are the lengths between notes.
- **Pitch.** The same results are the melody, each moved to the nearest note of one scale. In the code, `giDoor` opens the other tunings.

The order of the chords, the size of the tree and the mix were chosen by hand.

## The files

- `one-key.csd` is the music, for Csound 6.18.
- `index.html` is the light. It presses the same key again, in step with the music.
- `poem.html` reads the comments of the music file as a poem. It needs a web server: `python3 -m http.server`.

## Play it

    csound one-key.csd     # writes one-key.wav
