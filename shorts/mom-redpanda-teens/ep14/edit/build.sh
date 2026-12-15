#!/bin/bash
# EP14 준비 시간 차이: Kling A(5s)+B(8s)+C(5s), voices placed on generated mouth motion
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
for x in A B C; do ffmpeg -v error -y -i $C/clip_$x.mp4 -vf "$VF0" -an tmp/k$x.mp4; done
ffmpeg -v error -y -i tmp/kA.mp4 -i tmp/kB.mp4 -i tmp/kC.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/kbase.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/kbase.mp4)
BAD=( "t0920|0|3.9" "t0925|3.9|7.54" "t0933|7.54|9.84" "t0941|9.84|11.44" "t0949|11.44|13.08" "t0956|13.08|99" )
CAPS=( "스킨|0|1" "로션|1|2" "선크림|2|3.85" "엄마는 준비 끝~|3.9|5.3"
       "기초|5.3|7.54" "베이스|7.54|9.84" "볼터치|9.84|11.44" "입술까지|11.44|13.08"
       "엄마 빨리! 늦겠어!!|14.15|15.9" "(.......)|16.4|99" )
IN="-i tmp/kbase.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/kv.mp4
# m1 voice starts 0.16s into its cut; d1 at 0.08s
ffmpeg -v error -y -i tmp/kv.mp4 -i ../audio/m1.wav -i ../audio/d1.wav -filter_complex \
"[1]atempo=1.12,adelay=3760|3760[a];[2]adelay=14100|14100[b];[a][b]amix=2:normalize=0,apad[o]" \
-map 0:v -map "[o]" -c:v copy -c:a aac -b:a 192k -t $DUR ../final/ep14_준비시간차이.mp4
echo built $DUR
