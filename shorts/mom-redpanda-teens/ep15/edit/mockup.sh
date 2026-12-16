#!/bin/bash
# free still preview: caller badges, ring, captions (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
seg(){ ffmpeg -v error -y -framerate 30 -loop 1 -t $3 -i ../assets/$2 -vf "scale=1080:1920:flags=lanczos,zoompan=z='1+0.0008*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -t $3 tmp/$1.mp4; }
seg a frame_A.png 3; seg b frame_B.png 8; seg c frame_C.png 5
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/base.mp4
BAD=( "t_mart|0|3" "call_mom|3|5.4" "call_bf|5.4|7.6" "call_bf2|7.6|11" )
CAPS=( "딸~ 저녁 뭐 먹고 싶어?|0.6|2.5" "몰라… 아무거나|3.5|5.1" "웅~ 윤아~ 뭐해쪄~?|8|10.5" "…왜|13.45|14.1" "(.......)|14.3|16" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 20 -pix_fmt yuv420p -t 16 tmp/mock_v.mp4
# phone ring: two short bursts of a dual tone
ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=1.4" -f lavfi -i "sine=f=1318:d=1.4" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.5,0)':eval=frame,adelay=5500|5500,apad" -t 16 tmp/ring.wav
ffmpeg -v error -y -i tmp/ring.wav -i ../audio/m1_low.wav -i ../audio/d2.wav -i ../audio/d3.wav -i ../audio/d4.wav -filter_complex \
"[1]adelay=490|490[a];[2]adelay=3400|3400[b];[3]adelay=7910|7910[c];[4]adelay=13320|13320[d];[0][a][b][c][d]amix=5:normalize=0,apad" -t 16 tmp/mix.wav
ffmpeg -v error -y -i tmp/mock_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k ../final/ep15_mockup.mp4
echo done
