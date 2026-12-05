#!/usr/bin/env bash
# EP4: clip A + clip C + mom-glare still (slow zoom) ending; voice-first timeline, captions. AI audio dropped.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; AS=../assets; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 5 tmp/a.mp4
norm $C/clip_C.mp4 10 tmp/c.mp4
# ending still: mom glare, slow push-in
ffmpeg -v error -y -loop 1 -i $AS/frame_B.png -f lavfi -i anullsrc=r=48000:cl=stereo -t 2.3 \
  -vf "scale=2160:3840:flags=lanczos,zoompan=z='1+0.0012*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=69:s=1080x1920:fps=30,format=yuv420p" \
  -c:v libx264 -crf 18 -c:a aac -b:a 192k -shortest tmp/end.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/c.mp4 -i tmp/end.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# voice|start|caption-end|caption   (voice "-" = caption only)
LINES=(
  "m1|0.2|1.5|오늘 학교 어땠어?"
  "s1|1.6|2.5|몰라."
  "m2|2.55|3.9|점심은 뭐 먹었어?"
  "s2|3.95|5.0|급식."
  "m4|5.15|6.1|…용돈 줄까?"
  "s4|6.2|8.3|엄마! 오늘 학교에서 있잖아~!"
  "-|8.3|10.2|진짜 웃긴 일 있었는데~"
  "chat|10.25|12.9|(쫑알쫑알쫑알~)"
  "s6|13.0|15.0|…그래서 만 원이면 돼!"
  "-|15.0|17.3|(.......)"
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
ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep4_molla.mp4"
echo "done: $OUT/ep4_molla.mp4"
