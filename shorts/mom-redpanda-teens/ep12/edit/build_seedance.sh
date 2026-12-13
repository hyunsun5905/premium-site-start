#!/usr/bin/env bash
# EP12 Seedance cut B version: A (fridge POV, food right in front) + B (mom serves cooked dishes).
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
seg() { ffmpeg -v error -y -ss "$2" -t "$3" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$4$VF0" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac -b:a 192k "$5"; }
seg $C/clip_A.mp4 0 6.04 "" tmp/a.mp4
seg $C/clip_B_seedance_fail.mp4 0 1.9 "crop=240:427:148:105," tmp/b1.mp4   # punch-in on mom: daughter's mouth is open here
seg $C/clip_B_seedance_fail.mp4 1.9 5.17 "" tmp/b2.mp4
ffmpeg -v error -y -i tmp/b1.mp4 -i tmp/b2.mp4 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac tmp/b.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
A_LEN=6.04
rel() { case $1 in B*) echo "$A_LEN+${1#B}" | bc;; *) echo "$1";; esac; }

# voice|start|caption-end|tempo|caption  (periods are stripped from captions)
LINES=(
  "s1|0.4|3.45|1.0|엄마~ 먹을 거 없어~"
  "d1|3.75|5.85|1.0|진짜 아무것도 없어"
  "m1|B0.2|B1.9|1.0|자, 군만두랑 쏘야"
  "d2|B2.8|B3.9|1.0|…이게 어디 있었어?"
  "m2|B4.0|B4.75|1.0|냉장고"
  "m3|B4.82|B7.1|1.1|왜 엄마 눈에만 보일까~"
)
END_T=B9  # no room for the (.......) card in this version

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
cap() { printf '%s' "${3//./}" > tmp/cap$4.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$4.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$1,$2)',"; }
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e tp t <<< "$l"; s=$(rel $s); e=$(rel $e)
  ms=$(echo "$s*1000/1" | bc); args+=(-i "$AU/$f.wav")
  fc+="[$n:a]atempo=$tp,loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; cap "$s" "$e" "$t" $n; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
printf '%s' "(.......)" > tmp/capend.txt
VF+="drawtext=fontfile=$FONT:textfile=tmp/capend.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:x=(w-text_w)/2:y=h*0.55:enable='gte(t,$(rel $END_T))',"

card() { local s=$1 e=$2 t=$3 k=$4; EC="enable='between(t,$s,$e)'"; printf '%s' "$t" > tmp/k$k.txt
  VF+="drawbox=x=60:y=170:w=iw-120:h=130:color=0x13131A@0.85:t=fill:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k$k.txt:fontcolor=0xF5F5F0:fontsize=54:x=(w-text_w)/2:y=205:$EC,"; }
card 0 1.6 "밤 10:40 · 학원 다녀와서" 1
card "$(rel B0)" "$(rel B1.0)" "10분 뒤" 2

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep12_fridge_seedance.mp4"
echo "done: $OUT/ep12_fridge_seedance.mp4"
