#!/usr/bin/env bash
# EP11 shuttle: A (asleep, offscreen "5단지", window view frozen = bus stopped) + B (9단지 wake-up, punch-in on daughter) + C (mom's car, asleep again).
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
seg() { ffmpeg -v error -y -ss "$2" -t "$3" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$4$VF0" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac -b:a 192k "$5"; }
seg $C/clip_A_fix.mp4 0 5.04 "" tmp/a.mp4
seg $C/clip_B.mp4 0 3.8 "" tmp/b1.mp4
seg $C/clip_B.mp4 3.8 1.4 "crop=300:533:330:330," tmp/b2.mp4   # punch-in on daughter for her question (she wakes at ~3.25s)
seg $C/clip_B.mp4 5.2 2.84 "" tmp/b3.mp4
seg $C/clip_C.mp4 0 6.04 "" tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b1.mp4 -i tmp/b2.mp4 -i tmp/b3.mp4 -i tmp/c.mp4 -filter_complex \
  "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a][4:v][4:a]concat=n=5:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
A_LEN=5.04; B_LEN=8.04
rel() { case $1 in B*) echo "$A_LEN+${1#B}" | bc;; C*) echo "$A_LEN+$B_LEN+${1#C}" | bc;; *) echo "$1";; esac; }

# voice|start|caption-end|tempo|caption
LINES=(
  "k1|0.5|3.95|1.0|5단지! 5단지 내리세요!"
  "k2|B0.2|B1.72|1.0|9단지!"
  "d1|B3.95|B5.1|1.0|…여기 어디예요?"
  "k3|B5.25|B7.08|1.1|어! 너 5단지 아니야!"
  "d2|B7.12|B8.0|1.0|…네…"
  "m1|C0.9|C2.6|1.0|기사님한테 죄송하다고 했어?"
  "m2|C4.2|C5.05|1.0|…벌써 자?"
)
END_T=C5.15

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
cap() { printf '%s' "$3" > tmp/cap$4.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$4.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$1,$2)',"; }
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e tp t <<< "$l"; s=$(rel $s); e=$(rel $e)
  ms=$(echo "$s*1000/1" | bc); args+=(-i "$AU/$f.wav")
  fc+="[$n:a]atempo=$tp,loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; cap "$s" "$e" "$t" $n; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
cap "$(rel $END_T)" 99 "(.......)" end

card() { local s=$1 e=$2 t=$3 k=$4; EC="enable='between(t,$s,$e)'"; printf '%s' "$t" > tmp/k$k.txt
  VF+="drawbox=x=60:y=170:w=iw-120:h=130:color=0x13131A@0.85:t=fill:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k$k.txt:fontcolor=0xF5F5F0:fontsize=54:x=(w-text_w)/2:y=205:$EC,"; }
card 0 2.6 "10:20 학원 끝나고 집에 가는길" 1
card "$(rel C0)" "$(rel C0.85)" "기사님 유턴 · 엄마랑 중간에서 접선" 2

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep11_shuttle_v2.mp4"
echo "done: $OUT/ep11_shuttle_v2.mp4"
