#!/usr/bin/env bash
# EP10 allowance deal: clip A (sofa pitch) + clip B (laundry handover), lines on measured mouth movement, chore-list card.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$VF0" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 ${A_LEN:-8.04} tmp/a.mp4
norm $C/clip_B.mp4 ${B_LEN:-7.04} tmp/b.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
A_LEN=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/a.mp4)

# voice|start|caption-end|caption  (B-prefixed times are relative to clip B)
LINES=(
  "d1|0.3|2.95|엄마, 중1 평균 용돈이 5만 원이래."
  "d2|3.05|4.45|나만 3만 원이야!"
  "m1|4.6|6.65|그래? 그럼 평균대로 하자~"
  "d3|6.6|7.4|진짜?!"
  "m2|B0.4|B2.5|중1 평균… 집안일도 하더라?"
  "d4|B3.9|B5.95|…그냥 지금도 괜찮은 거 같아."
)
END_T=B6.0
rel() { [[ $1 == B* ]] && echo "$A_LEN+${1#B}" | bc || echo "$1"; }

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
cap() { printf '%s' "$3" > tmp/cap$4.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$4.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$1,$2)',"; }
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"; s=$(rel $s); e=$(rel $e)
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  tempo=""
  fc+="[$n:a]${tempo}loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; cap "$s" "$e" "$t" $n; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
cap "$(rel $END_T)" 99 "(.......)" end

card() { local s=$1 e=$2 t1=$3 t2=$4 k=$5; EC="enable='between(t,$s,$e)'"
  printf '%s' "$t1" > tmp/k${k}a.txt; printf '%s' "$t2" > tmp/k${k}b.txt
  VF+="drawbox=x=60:y=170:w=520:h=170:color=0x13131A@0.85:t=fill:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k${k}a.txt:fontcolor=0x9C9CA8:fontsize=34:x=95:y=195:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k${k}b.txt:fontcolor=0xF5F5F0:fontsize=64:x=95:y=245:$EC,"; }
# chore-list card over the laundry pile, from mom's counter-offer to the end (faces stay clear)
CS=$(rel B2.6); EC="enable='gte(t,$CS)'"
printf '%s' "중1 평균 집안일" > tmp/l0.txt; printf '%s' "설거지" > tmp/l1.txt; printf '%s' "빨래 개기" > tmp/l2.txt; printf '%s' "분리수거" > tmp/l3.txt
VF+="drawbox=x=190:y=1190:w=700:h=430:color=0xF8F7F4@0.96:t=fill:$EC,"
VF+="drawbox=x=190:y=1190:w=700:h=105:color=0xE8A33D@1:t=fill:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/l0.txt:fontcolor=0x0A0A0F:fontsize=56:x=(w-text_w)/2:y=1215:$EC,"
for i in 1 2 3; do y=$((1235+i*95))
  VF+="drawbox=x=260:y=$((y+6)):w=48:h=48:color=0x0A0A0F:t=5:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/l$i.txt:fontcolor=0x0A0A0F:fontsize=58:x=340:y=$y:$EC,"; done

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep10_allowance.mp4"
echo "done: $OUT/ep10_allowance.mp4"
