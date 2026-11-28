#!/usr/bin/env bash
# Usage: build.sh FONT_PATH  — joins clips A/B/C and burns in reference-style captions.
set -euo pipefail
cd "$(dirname "$0")"
FONT="$1"
C=../clips
OUT=../final
mkdir -p "$OUT" tmp

# clip file : trim start : trim length
A="$C/clip_A_cut4s.mp4"; A_SS=0; A_T=4
B="${CLIP_B:-$C/clip_B_v2.mp4}"; B_SS=${B_SS:-0}; B_T=${B_T:-5}
CC="$C/clip_C_v1.mp4"; C_SS=0; C_T=6

norm() { ffmpeg -v error -y -ss "$2" -i "$1" -t "$3" \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,fps=30,format=yuv420p" \
  -af "aresample=48000,aformat=channel_layouts=stereo" -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$4"; }
norm "$A" $A_SS $A_T tmp/a.mp4
norm "$B" $B_SS $B_T tmp/b.mp4
norm "$CC" $C_SS $C_T tmp/c.mp4

ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# Captions: start end text  (times on the joined timeline)
A_END=$A_T; B_END=$(echo "$A_T+$B_T" | bc); C_END=$(echo "$B_END+$C_T" | bc)
CAPS=(
  "0|2.3|아들~ 엄마랑 얘기 좀 할까?"
  "2.3|$A_END|나중에."
  "$A_END|$(echo "$A_END+${B_CAP1:-2.2}" | bc)|엄마 문 닫아!!"
  "$(echo "$A_END+${B_CAP1:-2.2}" | bc)|$B_END|아, 응!"
  "$B_END|$(echo "$B_END+3" | bc)|...뭐지?"
  "$(echo "$B_END+3" | bc)|$C_END|(.......)"
)
VF=""
i=0
for cap in "${CAPS[@]}"; do
  IFS='|' read -r s e t <<< "$cap"
  printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=78:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.52:enable='between(t,$s,$e)',"
  i=$((i+1))
done
ffmpeg -v error -y -i tmp/joined.mp4 -vf "${VF%,}" -c:v libx264 -crf 18 -preset slow -c:a copy -movflags +faststart "$OUT/redpanda_mom_shorts.mp4"
echo "done: $OUT/redpanda_mom_shorts.mp4"
