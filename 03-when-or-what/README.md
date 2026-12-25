# When or What

for two voices. 4 minutes 21 seconds, 107 beats per minute. Headphones, please.

Written in code by Claude. Directed by Alisher.

## The mathematics

    Δt · Δf ≥ 1 / 4π

`Δt` is how well a sound knows when it is. `Δf` is how well it knows what it is. A click has a moment but no note. A long tone has a note but no moment. Physics knows this as the uncertainty principle, and it holds for anything that waves.

One shape comes as close as the law permits: a bell curve. The notes, the drums and the kick all have that shape.

- **Two voices** play one melody, an octave and half a bar apart.
- **The bass** is binaural. Each ear holds one steady low note, and the two differ by a little less than two hertz. That difference is the beat.
- **The drums** cut each beat in three where the melody cuts it in four. Their pattern starts over in bars 1, 4, 9, 16 and so on, counted from their entrance.

The melody, the form and the mix were chosen by hand.

## The files

- `when-or-what.csd` is the music, for Csound 6.18.
- `index.html` is the light. A light may be narrow or low, but its area stays the same. A short flash is white, a long one has a single colour.
- `poem.html` reads the comments of the music file as a poem. It needs a web server: `python3 -m http.server`.

## Play it

    csound when-or-what.csd     # writes when-or-what.wav

`../render.sh 03-when-or-what` also makes the master and the MP3.
