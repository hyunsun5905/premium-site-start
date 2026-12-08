#!/usr/bin/env bash
# EP9 "I'll handle it": clip A (son's room, night) + clip B (breakfast table), lines placed on measured mouth movement.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$VF0" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 ${A_LEN:-10.04} tmp/a.mp4
norm $C/clip_B.mp4 ${B_LEN:-7.04} tmp/b.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -filter_complex "[0:v][0:a][1:v][1:a]concat=n=2:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
A_LEN=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/a.mp4)

# voice|start|caption-end|caption  (B-prefixed times are relative to clip B)
LINES=(
  "m1|0.2|1.4|시험공부 다 했어?"
  "s1|2.45|3.7|내가 알아서 할게~"
  "m2|3.72|5.82|내일 학교 끝나고 엄마가 데리러 갈까?"
  "s2|5.85|8.38|아~ 내가 알아서 한다고!"
  "m3|8.4|10.05|…그래~ 다 알아서 해."
  "s3|B0.4|B3.25|엄마!! 왜 안 깨웠어!!"
  "m4|B5.0|B6.35|니가 다 알아서 한다며?"
)
END_T=B6.4
rel() { [[ $1 == B* ]] && echo "$A_LEN+${1#B}" | bc || echo "$1"; }

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
cap() { printf '%s' "$3" > tmp/cap$4.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$4.txt:fontcolor=white:fontsize=60:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$1,$2)',"; }
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"; s=$(rel $s); e=$(rel $e)
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  tempo=""; [ "$f" = m3 ] && tempo="atempo=1.05,"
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
card 0 1.5 "시험 기간" "밤 11:40" 1
card $A_LEN $(rel B1.5) "다음 날" "오전 8:32" 2

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep9_alaseo.mp4"
echo "done: $OUT/ep9_alaseo.mp4"
