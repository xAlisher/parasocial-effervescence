#!/bin/sh
# ./render.sh 01-nobody-conducts   plays the code into a wav, a 24-bit master and an mp3
set -e
cd "$(dirname "$0")/${1%/}"
case "$1" in
  01*) n=nobody-conducts; loud=-14.5; feel="attack=4:release=120"; cut="";      gain=6.4 ;;
  02*) n=one-key;         loud=-16;   feel="attack=4:release=120"; cut="-t 262"; gain="" ;;
  03*) n=when-or-what;    loud=-16.5; feel="attack=1:release=60";  cut="";      gain="" ;;
esac
csound $n.csd
if [ -z "$gain" ]; then
  now=$(ffmpeg -nostats -i $n.wav -af ebur128 -f null - 2>&1 | tail -9 | grep 'I:' | awk '{print $2}')
  gain=$(python3 -c "print(round($loud - ($now), 2))")
fi
ffmpeg -y -loglevel error -i $n.wav $cut -af "volume=${gain}dB,aresample=192000,alimiter=limit=0.84:level=0:$feel,aresample=48000" -c:a pcm_s24le $n-master.wav
ffmpeg -y -loglevel error -i $n-master.wav -b:a 320k $n.mp3
echo "$n: gain $gain dB"
