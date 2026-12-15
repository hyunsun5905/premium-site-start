#!/bin/bash
# free still-image preview: timing, clock badges, captions (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
A=../assets
seg(){ # name img dur
  ffmpeg -v error -y -framerate 30 -loop 1 -t $3 -i $A/$2 -vf "scale=1080:1920:flags=lanczos,zoompan=z='1+0.0008*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,format=yuv420p" -t $3 tmp/$1.mp4
}
seg a frame_A.png 5; seg b frame_B.png 8; seg c frame_C.png 5
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/base.mp4
CAPS=( "스킨|0|1" "로션|1|2" "선크림|2|3.1" "엄마는 준비 끝~|3.2|5"
       "기초|5|7" "베이스|7|9" "볼터치|9|11" "입술까지|11|13"
       "엄마 빨리! 늦겠어!!|13.6|15.5" "(.......)|15.8|18" )
BAD=( "t0920|0|3.2" "t0925|3.2|7" "t0933|7|9" "t0941|9|11" "t0949|11|13" "t0956|13|18" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 20 -pix_fmt yuv420p -t 18 tmp/mock_v.mp4
ffmpeg -v error -y -i tmp/mock_v.mp4 -i ../audio/m1.wav -i ../audio/d1.wav -filter_complex "[1]adelay=3150|3150[a];[2]adelay=13600|13600[b];[a][b]amix=2:normalize=0,apad[o]" -map 0:v -map "[o]" -c:v copy -c:a aac -b:a 192k -t 18 ../final/ep14_mockup.mp4
echo done
