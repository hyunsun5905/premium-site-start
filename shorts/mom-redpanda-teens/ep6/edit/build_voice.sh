#!/usr/bin/env bash
# EP6: clip A + clip B + evidence still (slow push-in); voice-first timeline, captions. AI audio dropped.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; AS=../assets; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 5 tmp/a.mp4
norm $C/clip_B_fixed.mp4 4 tmp/b.mp4
ffmpeg -v error -y -loop 1 -i $AS/frame_C.png -f lavfi -i anullsrc=r=48000:cl=stereo -t 4.5 \
  -vf "scale=2160:3840:flags=lanczos,zoompan=z='1+0.0009*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=135:s=1080x1920:fps=30,format=yuv420p" \
  -c:v libx264 -crf 18 -c:a aac -b:a 192k -shortest tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# voice|start|caption-end|caption   (voice "-" = caption only)
LINES=(
  "d1|0.2|2.2|엄마~ 이거 프린트 좀 해줘!"
  "m1|2.3|4.1|…멀티탭 코드 좀 꽂아 놔~"
  "d2|4.2|5.0|응~"
  "m2|5.2|6.0|인쇄~"
  "m3|7.1|8.4|…왜 안 나와?"
  "d3|9.2|9.9|꽂았는데?"
  "-|9.9|11.5|근데 그거 어디다 꽂는 거야?"
  "-|11.6|13.5|(.......)"
)
args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1; k=0
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"
  k=$((k+1)); printf '%s' "$t" > tmp/cap$k.txt
  Y=0.55; [ "$(echo "$s >= 9" | bc)" = 1 ] && Y=0.30   # keep evidence-photo power strip uncovered
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$k.txt:fontcolor=white:fontsize=62:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*$Y:enable='between(t,$s,$e)',"
  [ "$f" = "-" ] && continue
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  fc+="[$n:a]loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep6_plug.mp4"
echo "done: $OUT/ep6_plug.mp4"
