#!/usr/bin/env bash
# EP13 1초 답장: A(walk) -> A2(phone POV swipe) -> B(mom) -> A tail(reply, phone vertical)
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; O=overlays; OUT=../final; mkdir -p "$OUT" tmp
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
enc=(-c:v libx264 -crf 18 -pix_fmt yuv420p -an)

# 1) walking, gaming
ffmpeg -v error -y -ss 0 -t 2.3 -i $C/clip_A.mp4 -vf "$VF0" "${enc[@]}" tmp/s1.mp4

# 2) phone POV: banner drops in, flies off left with the swipe (covers Kling's garbled mini banner)
ffmpeg -v error -y -ss 0.5 -t 2.12 -i $C/clip_A2.mp4 -loop 1 -i $O/noti_s.png -filter_complex \
"[0:v]$VF0[v];[1:v]format=rgba,fade=t=in:st=0.1:d=0.12:alpha=1[n];\
[v][n]overlay=x='260-36*t-900*max(0,(t-1.97)/0.13)':y='608-240*max(0,1-(t-0.1)/0.18)':enable='between(t,0.1,2.12)':shortest=1,format=yuv420p" \
"${enc[@]}" tmp/s2.mp4

# 3) mom: sent bubbles read-but-ignored, then pizza bubble
ffmpeg -v error -y -ss 0 -t 4.6 -i $C/clip_B.mp4 -i $O/m_b1.png -i $O/m_b2.png -i $O/m_b3.png -i $O/one.png -filter_complex \
"[0:v]$VF0[v];[4:v]split=3[o1][o2][o3];\
[v][1:v]overlay=701:60[a];[a][2:v]overlay=756:170[b];[b][3:v]overlay=701:280:enable='gte(t,3.9)'[c];\
[c][o1]overlay=660:105:enable='lt(t,1.0)'[d];[d][o2]overlay=715:215:enable='lt(t,1.0)'[e];[e][o3]overlay=660:325:enable='between(t,3.9,4.25)',format=yuv420p" \
"${enc[@]}" tmp/s3.mp4

# 4) son stops, flips phone vertical, replies in a flash
ffmpeg -v error -y -ss 4.0 -t 4.04 -i $C/clip_A.mp4 -i $O/r1.png -i $O/r2.png -i $O/r3.png -filter_complex \
"[0:v]$VF0[v];[v][1:v]overlay=30:620:enable='gte(t,1.35)'[a];[a][2:v]overlay=30:735:enable='gte(t,1.6)'[b];\
[b][3:v]overlay=30:860:enable='gte(t,1.85)',format=yuv420p" "${enc[@]}" tmp/s4.mp4

printf "file 's1.mp4'\nfile 's2.mp4'\nfile 's3.mp4'\nfile 's4.mp4'\n" > tmp/list.txt
ffmpeg -v error -y -f concat -safe 0 -i tmp/list.txt -c copy tmp/joined.mp4

# notification ding
ffmpeg -v error -y -f lavfi -i "sine=f=1318:d=0.12" -f lavfi -i "sine=f=1760:d=0.22" -filter_complex \
"[0:a]afade=t=out:st=0.08:d=0.04[a];[1:a]adelay=110|110,afade=t=out:st=0.25:d=0.08[b];[a][b]amix=inputs=2:normalize=0,volume=0.35,aresample=48000" tmp/ding.wav

# voice|start|caption-end|caption   (periods stripped)
LINES=(
  "m1|4.72|6.6|읽고 답이 없네…"
  "m2|7.32|8.4|피자 시킬까?"
  "m3|11.52|13.06|답장은 1초네"
)
DINGS=(2.42 8.32 10.37 10.62 10.87)

args=(-i tmp/joined.mp4 -f lavfi -t 14 -i anullsrc=r=48000:cl=stereo); fc=""; mix=""; VF=""; n=2
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"; ms=$(echo "$s*1000/1" | bc); args+=(-i "$AU/$f.wav")
  fc+="[$n:a]loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"; mix+="[v$n]"
  printf '%s' "${t//./}" > tmp/cap$n.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$n.txt:fontcolor=white:fontsize=62:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"
  n=$((n+1))
done
for d in "${DINGS[@]}"; do
  ms=$(echo "$d*1000/1" | bc); args+=(-i tmp/ding.wav); fc+="[$n:a]adelay=${ms}|${ms}[v$n];"; mix+="[v$n]"; n=$((n+1))
done
fc+="[1:a]${mix}amix=inputs=$((n-1)):normalize=0:duration=first,alimiter=limit=0.95[a]"

printf '%s' "밤 10:10 · 학원 끝나고 집 가는 길" > tmp/k1.txt
EC="enable='between(t,0,2.2)'"
VF+="drawbox=x=60:y=170:w=iw-120:h=130:color=0x13131A@0.85:t=fill:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/k1.txt:fontcolor=0xF5F5F0:fontsize=52:x=(w-text_w)/2:y=207:$EC,"

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF%,}[vout]" -map "[vout]" -map "[a]" -t 13.06 \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep13_reply.mp4"
echo "done: $OUT/ep13_reply.mp4"
