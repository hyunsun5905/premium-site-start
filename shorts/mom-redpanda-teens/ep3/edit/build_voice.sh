#!/usr/bin/env bash
# EP3: clips A/B, Fish Audio lines, script-matched captions, "ㅋㅋㅋ" tag. Original AI audio dropped.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "setpts=$3*PTS,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$4"; }
norm $C/clip_A_veo.mp4 7.04 1.0 tmp/a.mp4
norm $C/clip_B.mp4 4.4 1.0 tmp/b.mp4
norm $C/clip_C_close.mp4 3.3 1.0 tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# voice|start|caption-end|caption
LINES=(
  "m1|0.2|1.7|집에 오자마자 또 어디 가?"
  "d1|1.75|3.1|떡볶이 먹고 올게~"
  "m2|3.15|4.25|엄마가 해줄게!"
  "d2|4.3|7.0|엄마 떡볶이 맛없잖아."
  "m3|7.1|8.5|말 예쁘게 해야지!"
  "d3a|8.55|11.3|엄마 떡볶이는~ 건강한 맛이라서…"
  "d3b|11.35|12.3|나간다~♡"
)
args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  fc+="[$n:a]loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"
  printf '%s' "$t" > tmp/cap$n.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$n.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$s,$e)',"
  n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"

printf '%s' "ㅋㅋㅋㅋㅋㅋㅋㅋ" > tmp/kk.txt
VF+="drawtext=fontfile=$FONT:textfile=tmp/kk.txt:fontcolor=white:fontsize=72:borderw=6:bordercolor=black@0.9:x=(w-text_w)/2:y=h*0.30:enable='gte(t,13.1)'"

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep3_pretty_words.mp4"
echo "done: $OUT/ep3_pretty_words.mp4"
