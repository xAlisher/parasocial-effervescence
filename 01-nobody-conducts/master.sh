#!/bin/sh
# Final level and peak limiter. Everything else about the master is inside the .csd file.
set -e
cd "$(dirname "$0")"
F="volume=6.4dB,aresample=192000,alimiter=limit=0.84:level=0:attack=4:release=120,aresample=48000"
ffmpeg -y -loglevel error -i nobody-conducts.wav -af "$F" -c:a pcm_s24le nobody-conducts-master.wav
ffmpeg -y -loglevel error -i nobody-conducts.wav -af "$F" -b:a 320k nobody-conducts.mp3
