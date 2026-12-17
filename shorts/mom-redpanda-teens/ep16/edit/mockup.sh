#!/bin/bash
# free still preview: inserts, badge, captions, voices (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
seg(){ ffmpeg -v error -y -framerate 30 -loop 1 -t $3 -i $2 -vf "scale=1080:1920:flags=lanczos,zoompan=z='1+0.0008*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -t $3 tmp/$1.mp4; }
seg a1 ../assets/frame_A.png 3; seg i1 overlays/ins_lock.png 1; seg a2 ../assets/frame_A.png 2
seg b1 ../assets/frame_B.png 1; seg i2 overlays/ins_chess.png 1; seg b2 ../assets/frame_B.png 4
seg c ../assets/frame_C.png 8
L=""; n=0; for s in a1 i1 a2 b1 i2 b2 c; do L+=" -i tmp/$s.mp4"; n=$((n+1)); done
ffmpeg -v error -y $L -filter_complex "$(for i in $(seq 0 $((n-1))); do printf "[$i:v]"; done)concat=n=$n:v=1[v]" -map "[v]" -c:v libx264 -crf 20 -pix_fmt yuv420p tmp/base.mp4
CAPS=( "10시 땡~ 잠금 완료~|0.35|2.95" "흐흐… 한 판만 더|8.35|10.7" "너… 폰 잠겼잖아?!|12.3|15.2" "엄마… 체크메이트|15.7|18.45" "(.......)|18.6|20" )
VF="[0:v][1:v]overlay=50:90:enable='between(t,0,3)'"; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+=",drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)'"; done
ffmpeg -v error -y -i tmp/base.mp4 -i overlays/t_night.png -filter_complex "$VF[out]" -map "[out]" -c:v libx264 -crf 20 -pix_fmt yuv420p tmp/mock_v.mp4
ffmpeg -v error -y -f lavfi -i anullsrc=r=44100:cl=mono -i ../audio/m1.wav -i ../audio/s1.wav -i ../audio/m2.wav -i ../audio/s2.wav -filter_complex \
"[1]adelay=300|300[a];[2]adelay=8300|8300[b];[3]adelay=12300|12300[c];[4]adelay=15700|15700[d];[0][a][b][c][d]amix=5:normalize=0" -t 20 -ar 44100 tmp/mix.wav
ffmpeg -v error -y -i tmp/mock_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest ../final/ep16_mockup.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep16_mockup.mp4
