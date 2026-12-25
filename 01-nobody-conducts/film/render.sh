#!/bin/sh
# Needs qrcode for Python: pip install qrcode
# 16,530 frames, drawn one by one. This takes a while.
set -e
cd "$(dirname "$0")"
[ -d font ] || { npm pack @fontsource/spline-sans-mono >/dev/null; mkdir font; tar xzf fontsource-*.tgz -C font; rm fontsource-*.tgz; }
python3 make.py
python3 shoot.py 0 16530 picture.mp4
ffmpeg -y -loglevel error -i picture.mp4 -i ../nobody-conducts-master.wav \
  -filter_complex "[1:a]adelay=15000:all=1,apad=whole_dur=275.5[a]" \
  -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 320k -t 275.5 -movflags +faststart nobody-conducts-vertical.mp4
