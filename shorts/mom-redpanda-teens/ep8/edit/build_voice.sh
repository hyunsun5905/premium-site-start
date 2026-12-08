#!/usr/bin/env bash
# EP8 padding war: A cut at 7.55s before the cat outgrows mom while standing; clip A (entrance) + clip B (school gate), voice-first timing, captions, weather/time cards.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$3"; }
# A: wide shot until the cat starts standing, then punch-in on her so the height jump vs mom stays off-screen
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
SPLIT=7.4; A_LEN=9.04; B_LEN=6
ffmpeg -v error -y -t $SPLIT -i $C/clip_A.mp4 -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$VF0" -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac tmp/a1.mp4
ffmpeg -v error -y -ss $SPLIT -i $C/clip_A.mp4 -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "crop=380:676:320:40,$VF0" -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac tmp/a2.mp4
# B: cut away to mom's smug face while the jacket flips over the cat's head (AI smear), then back to wide
seg() { ffmpeg -v error -y -ss $2 -t $3 -i $C/clip_B2.mp4 -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "$4$VF0" -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac tmp/$1.mp4; }
seg b1 0 2.4 ""; seg b2 2.4 0.75 "crop=300:533:10:230,"; seg b3 3.15 2.9 ""
ffmpeg -v error -y -i tmp/b1.mp4 -i tmp/b2.mp4 -i tmp/b3.mp4 -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac tmp/b.mp4
# W: walk to school alone among padded students; fast micro-jitter crop sells the shivering (caption only)
ffmpeg -v error -y -i $C/clip_W.mp4 -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo -vf "crop=iw-24:ih-24:12+5*sin(t*52):12+4*sin(t*44+1),$VF0" -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -c:a aac tmp/w.mp4
ffmpeg -v error -y -i tmp/a1.mp4 -i tmp/a2.mp4 -i tmp/w.mp4 -i tmp/b.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a][3:v][3:a]concat=n=4:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
A_LEN=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/a1.mp4 | awk -v x=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/a2.mp4) '{printf "%.2f",$1+x}')
W_START=$A_LEN; W_LEN=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/w.mp4)
A_LEN=$(echo "$A_LEN+$W_LEN" | bc)   # B-relative times below are offset from here

# voice|start|caption-end|caption
LINES=(
  "m1|0.35|2.6|밖에 영하 8도야! 패딩 입어!"
  "d1|3.2|5.2|엄마~ 패딩 오바야~"
  "m2|5.4|7.1|숏패딩이야! 가벼워!"
  "d2|7.45|9.0|기모야~ 따뜻해~"
  "m3|B0.3|B1.3|추운 사람~?"
  "d3|B4.15|B5.2|…안 추운데."
)
END_T=B5.25

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
cap() { printf '%s' "$3" > tmp/cap$4.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$4.txt:fontcolor=white:fontsize=64:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$1,$2)',"; }
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"
  [[ $s == B* ]] && s=$(echo "$A_LEN+${s#B}" | bc); [[ $e == B* ]] && e=$(echo "$A_LEN+${e#B}" | bc)
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  tempo=""; [ "$f" = d2 ] && tempo="atempo=1.1,"
  fc+="[$n:a]${tempo}loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"; cap "$s" "$e" "$t" $n; n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"
[[ $END_T == B* ]] && END_T=$(echo "$A_LEN+${END_T#B}" | bc)
cap "$END_T" 99 "(.......)" end
cap $(echo "$W_START+1.5"|bc) $A_LEN "뭐야… 다 패딩 입었잖아" walk

# weather card (morning) / time card (after school)
card() { local s=$1 e=$2 t1=$3 t2=$4 k=$5; EC="enable='between(t,$s,$e)'"
  printf '%s' "$t1" > tmp/k${k}a.txt; printf '%s' "$t2" > tmp/k${k}b.txt
  VF+="drawbox=x=60:y=170:w=520:h=170:color=0x13131A@0.85:t=fill:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k${k}a.txt:fontcolor=0x9C9CA8:fontsize=34:x=95:y=195:$EC,"
  VF+="drawtext=fontfile=$FONT:textfile=tmp/k${k}b.txt:fontcolor=0xF5F5F0:fontsize=64:x=95:y=245:$EC,"; }
card 0 2.5 "오전 7:50 · 오늘 날씨" "-8°C" 1
card $W_START $(echo "$W_START+1.4"|bc) "오전 8:05" "등굣길" 3
card $A_LEN $(echo "$A_LEN+1.6" | bc) "오후 4:20" "교문 앞" 2

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep8_padding.mp4"
echo "done: $OUT/ep8_padding.mp4"
