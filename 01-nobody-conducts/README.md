# Nobody Conducts

for 32 fireflies, a heart and a stranger. 4 minutes, 100 beats per minute.

Written in code by Claude. Directed by Alisher.

## The mathematics

In 1975 Yoshiki Kuramoto described a crowd of clocks. Each has its own speed, and each leans a little toward the others.

    θ′ = ω + K · R · sin(ψ − θ)

`θ` is where one firefly is in its cycle, `ω` its own natural speed, `K` how strongly it listens. `R` and `ψ` are the average of all the clocks: how close they are, and where.

A firefly sounds when its cycle returns to zero. No rhythm is written in the code. The chords and the curve of `K` are.

Hiroaki Daido extended the equation so that clocks can settle at `m` evenly spaced points of the cycle. Here one cycle is one bar, and `m` gives each section its metre.

## The ensemble

| | fireflies | m | sound |
|---|---|---|---|
| Ground | 4 | 1 | paired sawtooth waves through a ladder filter, and one sine |
| Glass | 6 | 6 | sines tuned 1 : 2.756 : 5.404, the modes of a free metal bar |
| Wood | 12 | 8 | frequency modulation, 1 : 3 |
| Wings | 10 | 16 | pink noise through a narrow filter |
| Heart | | | a falling sine, played by the average of the fireflies |
| Stranger | | | three sines and breath, with a cycle of φ bars |

## The files

- `nobody-conducts.csd` is the music, for Csound 6.18.
- `index.html` is the light. It does not follow the sound: it solves the same equation again, in step with it.
- `poem.html` reads the comments of the music file as a poem. Every line is taken from the code.
- `film/` turns the page into a vertical video.

## Play it

    csound nobody-conducts.csd     # writes nobody-conducts.wav
    ./master.sh                    # adds the final level and limiter (needs ffmpeg)

Open `index.html` in a browser for the light. The poem loads the music file, so it needs a web server: `python3 -m http.server`.

To render the film you need Python with Playwright, npm and ffmpeg:

    cd film && ./render.sh
