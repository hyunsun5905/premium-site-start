#!/usr/bin/env bash
# EP5: clips A/B/C at natural speed, voice-first timeline, captions, card-approval overlay. AI audio dropped.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 6 tmp/a.mp4
norm $C/clip_B0.mp4 4 tmp/b0.mp4
norm $C/clip_B.mp4 5 tmp/b.mp4
norm $C/clip_C.mp4 5 tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b0.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a]concat=n=4:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# voice|start|caption-end|caption   (voice "-" = caption only)
LINES=(
  "d1|0.2|2.5|엄마~ 나 내일 생일인 거 알지?"
  "m1|2.6|3.4|…내일?!"
  "d2|3.5|6.0|갈비 먹고 싶어. 7시로 예약해줘~"
  "d0|6.2|8.2|얘들아~ 여기야!"
  "fr3|10.2|11.5|생일 축하해~!"
  "d3f|12.75|14.15|엄마 최고! 사랑해~♡"
  "m2f|14.2|15.3|엄마잖아~"
  "d4|15.4|17.3|나 애들이랑 좀 더 놀다 갈게~!"
  "-|17.7|20.1|(.......)"
)
args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1; k=0
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"
  k=$((k+1)); printf '%s' "$t" > tmp/cap$k.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$k.txt:fontcolor=white:fontsize=62:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$s,$e)',"
  [ "$f" = "-" ] && continue
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  fc+="[$n:a]loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"

# card-approval notification
printf '%s' "[엄마카드] 승인 · 일시불" > tmp/n1.txt
printf '%s' "○○갈비" > tmp/n2.txt
printf '%s' "268,000원" > tmp/n3.txt
EN="enable='gte(t,17.4)'"
VF+="drawbox=x=60:y=170:w=960:h=240:color=0xF5F5F0@0.96:t=fill:$EN,"
VF+="drawbox=x=90:y=200:w=56:h=56:color=0x2E6BE6@1:t=fill:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n1.txt:fontcolor=0x5A5A66:fontsize=34:x=166:y=210:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n2.txt:fontcolor=0x0A0A0F:fontsize=44:x=90:y=280:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n3.txt:fontcolor=0xD92D20:fontsize=56:x=90:y=338:$EN"

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep5_birthday.mp4"
echo "done: $OUT/ep5_birthday.mp4"
