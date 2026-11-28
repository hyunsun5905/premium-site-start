#!/usr/bin/env bash
# Mixes per-line voice clips (audio/*.wav) over the captioned final video.
set -euo pipefail
cd "$(dirname "$0")/.."
IN=final/redpanda_mom_shorts.mp4
OUT=final/redpanda_mom_shorts_voice.mp4
# clip:start_seconds
LINES="mom12:0.10 son:2.55 dau:4.55 mom3:6.45 mom4:9.70"
args=(-i "$IN"); fc="[0:a]volume=0.45[bg];"; mix="[bg]"; n=1
for l in $LINES; do
  f=${l%%:*}; t=${l##*:}; ms=$(echo "$t*1000/1" | bc)
  args+=(-i "audio/$f.wav")
  fc+="[$n:a]loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
ffmpeg -v error -y "${args[@]}" -filter_complex "$fc" -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 192k -movflags +faststart "$OUT"
echo "done: $OUT"
